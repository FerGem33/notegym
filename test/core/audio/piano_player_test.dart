import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_audio_engine.dart';

final _c4 = Pitch.parse('C4');
final _e4 = Pitch.parse('E4');
final _g4 = Pitch.parse('G4');
final _tooHigh = Pitch.parse('D6');

(FakeAudioEngine, PianoPlayer) _attached() {
  final engine = FakeAudioEngine();
  final player = PianoPlayer(engine)..attach('screen');
  engine.log.clear();
  return (engine, player);
}

const _second = Duration(seconds: 1);

void main() {
  // testWidgets gives timers a fake clock that pump() advances.
  testWidgets('notes ring over each other', (tester) async {
    final (engine, player) = _attached();

    expect(player.playNote(_c4), isTrue);
    expect(player.playNote(_e4), isTrue);

    expect(engine.log, ['play', 'play']);
    expect(engine.plays, [
      PianoSamples.voiceFor(_c4),
      PianoSamples.voiceFor(_e4),
    ]);
  });

  group('pressed notes', () {
    const millisecond = Duration(milliseconds: 1);

    testWidgets('sound while held, however long', (tester) async {
      final (engine, player) = _attached();

      final note = player.press(_c4)!;
      await tester.pump(_second * 3);
      expect(engine.plays, [PianoSamples.voiceFor(_c4)]);
      expect(engine.fades, isEmpty);

      note.release();
      // Held past the minimum, so it fades at once.
      expect(engine.fades, [0]);
      expect(engine.fadeTimes, {const Duration(milliseconds: 250)});
    });

    testWidgets('a quick tap still lasts half a second', (tester) async {
      final (engine, player) = _attached();

      player.press(_c4)!.release();

      await tester.pump(const Duration(milliseconds: 499));
      expect(engine.fades, isEmpty);
      await tester.pump(millisecond);
      expect(engine.fades, [0]);
    });

    testWidgets('releasing twice fades once', (tester) async {
      final (engine, player) = _attached();
      final note = player.press(_c4)!;
      await tester.pump(_second);

      note.release();
      note.release();

      expect(engine.fades, [0]);
    });

    testWidgets('each note is released on its own', (tester) async {
      final (engine, player) = _attached();
      player.press(_c4);
      final second = player.press(_e4)!;
      // The same pitch again, as when a key is struck twice.
      final third = player.press(_c4)!;
      await tester.pump(_second);

      second.release();
      expect(engine.fades, [1]);
      third.release();
      expect(engine.fades, [1, 2]);
    });

    testWidgets('stop leaves nothing to fade later', (tester) async {
      final (engine, player) = _attached();
      final tapped = player.press(_c4)!..release();
      final held = player.press(_e4)!;

      player.stop();
      await tester.pump(_second);
      held.release();
      tapped.release();

      expect(engine.fades, isEmpty);
      expect(engine.log.last, 'stop');
    });

    testWidgets('leaving with a key held is safe', (tester) async {
      final (engine, player) = _attached();
      final note = player.press(_c4)!;

      player.detach('screen');
      note.release();
      await tester.pump(_second);

      expect(engine.fades, isEmpty);
      expect(engine.outputOpen, isFalse);
    });

    testWidgets('nothing to hold when the note cannot sound', (tester) async {
      final (engine, player) = _attached();
      expect(player.press(_tooHigh), isNull);

      engine.playFails = true;
      expect(player.press(_c4), isNull);

      engine.playFails = false;
      player.detach('screen');
      expect(player.press(_c4), isNull);
      expect(engine.plays, isEmpty);
    });

    testWidgets('buttons, sequences and chords ring in full', (tester) async {
      final (engine, player) = _attached();

      player.playNote(_c4);
      player.playSequence([_c4, _e4], interval: _second);
      await tester.pump(_second * 5);

      expect(engine.fades, isEmpty);
    });
  });

  testWidgets('a sequence plays in order, one interval apart', (tester) async {
    final (engine, player) = _attached();

    player.playSequence([_c4, _e4, _g4], interval: _second);

    expect(engine.sounds, ['stop', 'play']);
    await tester.pump(const Duration(milliseconds: 999));
    expect(engine.plays, hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(engine.plays, hasLength(2));
    await tester.pump(_second);
    expect(engine.plays, [
      for (final pitch in [_c4, _e4, _g4]) PianoSamples.voiceFor(pitch),
    ]);
    await tester.pump(_second * 5);
    expect(engine.plays, hasLength(3));
  });

  testWidgets('the default interval is 800 ms', (tester) async {
    final (engine, player) = _attached();
    player.playSequence([_c4, _e4]);

    await tester.pump(const Duration(milliseconds: 800));

    expect(engine.plays, hasLength(2));
  });

  testWidgets('a chord goes to the engine as one call', (tester) async {
    final (engine, player) = _attached();

    expect(player.playChord([_c4, _e4, _g4]), isTrue);

    expect(engine.sounds, ['stop', 'together 3']);
    expect(engine.plays, isEmpty);
    expect(engine.chords.single, [
      for (final pitch in [_c4, _e4, _g4]) PianoSamples.voiceFor(pitch),
    ]);
  });

  testWidgets('stop cancels the notes still to come', (tester) async {
    final (engine, player) = _attached();
    player.playSequence([_c4, _e4, _g4], interval: _second);

    player.stop();
    await tester.pump(_second * 5);

    expect(engine.plays, hasLength(1));
    expect(engine.log.last, 'stop');
  });

  testWidgets('a new sequence or chord replaces the old one', (tester) async {
    final (engine, player) = _attached();

    player.playSequence([_c4, _e4], interval: _second);
    await tester.pump(const Duration(milliseconds: 500));
    player.playSequence([_g4, _c4], interval: _second);
    await tester.pump(_second * 3);

    expect(engine.plays.map((v) => v.asset).toList(), [
      for (final pitch in [_c4, _g4, _c4]) PianoSamples.voiceFor(pitch).asset,
    ]);

    player.playSequence([_c4, _e4], interval: _second);
    player.playChord([_c4, _g4]);
    await tester.pump(_second * 3);
    expect(engine.plays, hasLength(4));
  });

  testWidgets('a pitch without a sample plays nothing at all', (tester) async {
    final (engine, player) = _attached();

    expect(player.playNote(_tooHigh), isFalse);
    expect(player.playChord([_c4, _tooHigh]), isFalse);
    expect(player.playSequence([_c4, _tooHigh]), isFalse);
    expect(player.playChord([]), isFalse);

    expect(engine.log, isEmpty);
  });

  testWidgets('silent until a screen attaches', (tester) async {
    final engine = FakeAudioEngine();
    final player = PianoPlayer(engine);

    expect(player.playNote(_c4), isFalse);
    expect(player.playChord([_c4]), isFalse);
    expect(player.playSequence([_c4]), isFalse);
    expect(engine.log, isEmpty);
  });

  testWidgets('leaving stops everything and releases the output', (
    tester,
  ) async {
    final (engine, player) = _attached();
    player.playSequence([_c4, _e4], interval: _second);

    player.detach('screen');
    await tester.pump(_second * 3);

    expect(engine.plays, hasLength(1));
    expect(engine.log.sublist(engine.log.length - 2), ['stop', 'close']);
    expect(engine.outputOpen, isFalse);
    expect(player.playNote(_c4), isFalse);
  });

  testWidgets('with two screens, the output stays open for the other', (
    tester,
  ) async {
    final (engine, player) = _attached();
    player.attach('second');
    player.attach('second');

    player.detach('screen');
    expect(engine.outputOpen, isTrue);
    expect(player.playNote(_c4), isTrue);

    player.detach('second');
    player.detach('second');
    expect(engine.log.where((entry) => entry == 'close'), hasLength(1));
  });

  group('timed playback', () {
    const millisecond = Duration(milliseconds: 1);
    final notes = [
      (pitch: _c4, start: Duration.zero, length: _second),
      (pitch: _e4, start: _second, length: _second * 2),
      // The same pitch again must be struck again.
      (pitch: _e4, start: _second * 3, length: _second),
    ];

    testWidgets('each note starts and ends at its own time', (tester) async {
      final (engine, player) = _attached();
      final heard = <int>[];
      var ends = 0;

      expect(
        player.playTimed(notes, onNote: heard.add, onEnd: () => ends++),
        isTrue,
      );
      expect(heard, [0]);
      expect(engine.sounds, ['stop', 'play']);

      await tester.pump(_second - millisecond);
      expect(engine.plays, hasLength(1));
      await tester.pump(millisecond);
      expect(heard, [0, 1]);
      expect(engine.fades, [0]);

      await tester.pump(_second * 2);
      expect(heard, [0, 1, 2]);
      expect(engine.fades, [0, 1]);
      expect(ends, 0);

      await tester.pump(_second);
      expect(engine.fades, [0, 1, 2]);
      expect(ends, 1);
      expect(engine.fadeTimes, {PianoPlayer.timedFade});
      // Stopping afterwards doesn't report the end again.
      player.stop();
      expect(ends, 1);
    });

    testWidgets('stopping reports the end once and plays no more', (
      tester,
    ) async {
      final (engine, player) = _attached();
      var ends = 0;
      player.playTimed(notes, onEnd: () => ends++);

      player.stop();
      player.stop();
      await tester.pump(_second * 5);

      expect(ends, 1);
      expect(engine.plays, hasLength(1));
    });

    testWidgets('leaving the screen stops it', (tester) async {
      final (engine, player) = _attached();
      var ends = 0;
      player.playTimed(notes, onEnd: () => ends++);

      player.detach('screen');
      await tester.pump(_second * 5);

      expect(ends, 1);
      expect(engine.plays, hasLength(1));
    });

    testWidgets('does nothing off screen or without every sample', (
      tester,
    ) async {
      final (engine, player) = _attached();
      expect(
        player.playTimed([
          (pitch: _tooHigh, start: Duration.zero, length: _second),
        ]),
        isFalse,
      );
      player.detach('screen');
      expect(player.playTimed(notes), isFalse);
      expect(engine.plays, isEmpty);
    });
  });
}
