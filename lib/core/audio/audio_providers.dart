import 'package:final_proyect/core/audio/audio_engine.dart';
import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/audio/soloud_audio_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final audioEngineProvider = Provider<AudioEngine>((ref) {
  final engine = SoLoudAudioEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

/// A piano with its samples loaded. Loaded on first use and then kept.
/// Invalidate it to retry after a failure.
final pianoPlayerProvider = FutureProvider<PianoPlayer>((ref) async {
  final engine = ref.watch(audioEngineProvider);
  await engine.load(PianoSamples.assets);
  return PianoPlayer(engine);
}, retry: (retryCount, error) => null);
