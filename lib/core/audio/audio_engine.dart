/// One sample to play. [speed] shifts its pitch: 1 is as recorded.
class SampleVoice {
  const SampleVoice(this.asset, {this.speed = 1});

  final String asset;
  final double speed;

  @override
  bool operator ==(Object other) =>
      other is SampleVoice && other.asset == asset && other.speed == speed;

  @override
  int get hashCode => Object.hash(asset, speed);

  @override
  String toString() => 'SampleVoice($asset, ${speed.toStringAsFixed(4)})';
}

class AudioLoadException implements Exception {
  const AudioLoadException();

  @override
  String toString() => 'AudioLoadException';
}

/// Low-level sample playback, replaceable by a fake in tests.
abstract interface class AudioEngine {
  /// Loads every asset or none. Throws [AudioLoadException]; calling it again
  /// retries.
  Future<void> load(Iterable<String> assets);

  /// Returns a token for [fadeOut], or null if nothing started.
  Object? play(SampleVoice voice);

  /// Fades one sound from [play] to silence and ends it. Does nothing if it
  /// has already ended.
  void fadeOut(Object sound, Duration time);

  /// Starts all [voices] at the same instant.
  void playTogether(List<SampleVoice> voices);

  void stopAll();

  /// While true the audio output stays open, so notes start without delay.
  /// While false it closes when idle, to save battery.
  void keepOutputOpen(bool open);

  void dispose();
}
