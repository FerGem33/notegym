import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/credits.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:flutter_test/flutter_test.dart';

String _file(String name) => 'assets/audio/piano/$name.wav';

void main() {
  test('one recording every three semitones from C2 to C6', () {
    expect(PianoSamples.assets, hasLength(17));
    expect(PianoSamples.assets.take(5), [
      for (final name in ['C2', 'Ds2', 'Fs2', 'A2', 'C3']) _file(name),
    ]);
    expect(PianoSamples.assets.last, _file('C6'));
  });

  test('notes use the nearest recording', () {
    final semitone = pow(2, 1 / 12);
    for (final (pitch, file, speed) in [
      ('C4', 'C4', 1.0),
      ('Cs4', 'C4', semitone),
      ('D4', 'Ds4', 1 / semitone),
      ('Ds4', 'Ds4', 1.0),
      ('E4', 'Ds4', semitone),
      ('F4', 'Fs4', 1 / semitone),
      ('B4', 'C5', 1 / semitone),
      ('C2', 'C2', 1.0),
      ('B5', 'C6', 1 / semitone),
      ('C6', 'C6', 1.0),
    ]) {
      final voice = PianoSamples.voiceFor(Pitch.parse(pitch));
      expect(voice.asset, _file(file), reason: pitch);
      expect(voice.speed, closeTo(speed, 1e-9), reason: pitch);
    }
  });

  test('every note sounds at its pitch, shifted at most one semitone', () {
    for (var midi = 36; midi <= 84; midi++) {
      final voice = PianoSamples.voiceFor(Pitch.fromMidi(midi));
      final name = voice.asset.split('/').last.replaceAll('.wav', '');
      final recorded = Pitch.parse(name).midi;
      final sounding = recorded + 12 * log(voice.speed) / ln2;
      expect(sounding, closeTo(midi, 1e-6));
      expect((midi - recorded).abs(), lessThanOrEqualTo(1));
    }
  });

  test('spelling does not change the sound', () {
    expect(
      PianoSamples.voiceFor(Pitch.parse('Db4')),
      PianoSamples.voiceFor(Pitch.parse('Cs4')),
    );
    expect(
      PianoSamples.voiceFor(Pitch.parse('Cb4')),
      PianoSamples.voiceFor(Pitch.parse('B3')),
    );
  });

  test('covers C2 to C6 only', () {
    expect(PianoSamples.covers(Pitch.parse('B1')), isFalse);
    expect(PianoSamples.covers(Pitch.parse('C2')), isTrue);
    expect(PianoSamples.covers(Pitch.parse('C6')), isTrue);
    expect(PianoSamples.covers(Pitch.parse('Cs6')), isFalse);
  });

  test('every asset is a 3.5 s, 48 kHz, 16-bit mono WAV', () {
    for (final asset in PianoSamples.assets) {
      final bytes = File(asset).readAsBytesSync();
      final header = ByteData.sublistView(bytes, 0, 44);
      expect(String.fromCharCodes(bytes, 0, 4), 'RIFF', reason: asset);
      expect(header.getUint16(20, Endian.little), 1, reason: 'PCM');
      expect(header.getUint16(22, Endian.little), 1, reason: 'mono');
      expect(header.getUint32(24, Endian.little), 48000, reason: asset);
      expect(header.getUint16(34, Endian.little), 16, reason: asset);
      expect(bytes.length, closeTo(44 + 3.5 * 48000 * 2, 100), reason: asset);
    }
  });

  testWidgets('the credits include the author and the license', (tester) async {
    final entries = await tester.runAsync(() => assetLicenses().toList());
    final piano = entries!.singleWhere(
      (entry) => entry.packages.single.startsWith('Salamander'),
    );
    final text = piano.paragraphs.map((p) => p.text).join(' ');

    expect(text, contains('Alexander Holm'));
    expect(text, contains('creativecommons.org/licenses/by/3.0'));
    expect(text, contains('Changes made'));
    expect(text, contains('Attribution 3.0 Unported'));
    expect(entries, hasLength(3));
  });
}
