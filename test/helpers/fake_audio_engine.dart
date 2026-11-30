import 'dart:async';

import 'package:final_proyect/core/audio/audio_engine.dart';

/// Records what would be played.
class FakeAudioEngine implements AudioEngine {
  /// `play`, `together <count>`, `fade <sound>`, `stop`, `open`, `close`.
  final log = <String>[];

  final plays = <SampleVoice>[];
  final chords = <List<SampleVoice>>[];

  /// Sounds faded out. A sound's token is its index in [plays].
  final fades = <int>[];
  final fadeTimes = <Duration>{};
  final loads = <List<String>>[];
  bool outputOpen = false;
  bool loadFails = false;
  bool disposed = false;

  /// Holds loading until completed.
  Completer<void>? loadGate;

  /// Calls that make or stop sound, without the output ones.
  List<String> get sounds =>
      log.where((entry) => entry != 'open' && entry != 'close').toList();

  @override
  Future<void> load(Iterable<String> assets) async {
    loads.add(assets.toList());
    await loadGate?.future;
    if (loadFails) throw const AudioLoadException();
  }

  /// Makes [play] fail to start, as a real engine can.
  bool playFails = false;

  @override
  Object? play(SampleVoice voice) {
    if (playFails) return null;
    plays.add(voice);
    log.add('play');
    return plays.length - 1;
  }

  @override
  void fadeOut(Object sound, Duration time) {
    fades.add(sound as int);
    fadeTimes.add(time);
    log.add('fade $sound');
  }

  @override
  void playTogether(List<SampleVoice> voices) {
    chords.add(voices);
    log.add('together ${voices.length}');
  }

  @override
  void stopAll() => log.add('stop');

  @override
  void keepOutputOpen(bool open) {
    outputOpen = open;
    log.add(open ? 'open' : 'close');
  }

  @override
  void dispose() => disposed = true;
}
