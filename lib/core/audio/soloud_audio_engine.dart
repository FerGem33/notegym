import 'package:final_proyect/core/audio/audio_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

/// [AudioEngine] on flutter_soloud.
class SoLoudAudioEngine implements AudioEngine {
  /// Matches the samples and what Android phones use, avoiding a resample.
  static const _sampleRate = 48000;

  /// About 11 ms at 48 kHz. Smaller is quicker but can crackle.
  static const _bufferFrames = 512;

  /// Leaves headroom: a four-note chord stays below clipping.
  static const _voiceVolume = 0.5;

  static const _maxVoices = 32;

  /// A short fade, so stopping doesn't click.
  static const _stopFade = Duration(milliseconds: 40);

  static const _idleTimeout = Duration(milliseconds: 500);

  final SoLoud _soloud = SoLoud.instance;
  final _sources = <String, AudioSource>{};
  final _voices = <SoundHandle>[];

  @override
  Future<void> load(Iterable<String> assets) async {
    try {
      if (!_soloud.isInitialized) {
        await _soloud.init(sampleRate: _sampleRate, bufferSize: _bufferFrames);
        _soloud.setMaxActiveVoiceCount(_maxVoices);
      }
      for (final asset in assets) {
        _sources[asset] ??= await _soloud.loadAsset(asset);
      }
    } catch (error) {
      // The type only: messages can contain file paths on the phone.
      if (kDebugMode) debugPrint('Audio load failed: ${error.runtimeType}');
      // Start clean, so a retry can't keep a half-working engine.
      dispose();
      throw const AudioLoadException();
    }
  }

  @override
  Object? play(SampleVoice voice) {
    SoundHandle? started;
    _guard(() {
      final handle = _prepare(voice);
      if (handle == null) return;
      _soloud.setPause(handle, false);
      started = handle;
    });
    return started;
  }

  @override
  void fadeOut(Object sound, Duration time) =>
      _guard(() => _fadeAndStop(sound as SoundHandle, time));

  void _fadeAndStop(SoundHandle handle, Duration time) {
    if (!_soloud.getIsValidVoiceHandle(handle)) return;
    _soloud.fadeVolume(handle, 0, time);
    _soloud.scheduleStop(handle, time);
  }

  @override
  void playTogether(List<SampleVoice> voices) => _guard(() {
    final handles = [for (final voice in voices) ?_prepare(voice)];
    // Unpausing a group happens under one lock of the mixer, so every note
    // starts in the same audio buffer.
    final group = _soloud.createVoiceGroup();
    _soloud.addVoicesToGroup(group, handles);
    _soloud.setPause(group, false);
    _soloud.destroyVoiceGroup(group);
  });

  /// A paused voice at the right volume and speed.
  SoundHandle? _prepare(SampleVoice voice) {
    final source = _sources[voice.asset];
    if (source == null) return null;
    final handle = _soloud.play(source, volume: _voiceVolume, paused: true);
    if (voice.speed != 1) _soloud.setRelativePlaySpeed(handle, voice.speed);
    _voices
      ..removeWhere((old) => !_soloud.getIsValidVoiceHandle(old))
      ..add(handle);
    return handle;
  }

  @override
  void stopAll() => _guard(() {
    for (final handle in _voices) {
      _fadeAndStop(handle, _stopFade);
    }
    _voices.clear();
  });

  @override
  void keepOutputOpen(bool open) => _guard(() {
    // Null means never close. Reopening takes long enough to feel late.
    _soloud.setAudioDeviceIdleTimeout(open ? null : _idleTimeout);
  });

  /// A sound that fails to play must not break the screen.
  void _guard(void Function() action) {
    if (!_soloud.isInitialized) return;
    try {
      action();
    } catch (error) {
      if (kDebugMode) debugPrint('Audio playback failed: ${error.runtimeType}');
    }
  }

  @override
  void dispose() {
    _voices.clear();
    _sources.clear();
    if (_soloud.isInitialized) _soloud.deinit();
  }
}
