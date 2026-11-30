import 'package:final_proyect/core/audio/audio_providers.dart';
import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Wrap a screen that plays the piano. It preloads the samples, and silences
/// the piano as soon as the screen is covered or left (including by a dialog)
/// or the app stops being in the foreground.
class PianoAudioScope extends ConsumerStatefulWidget {
  const PianoAudioScope({super.key, required this.builder});

  /// [piano] is loading, ready or failed; [retry] loads again.
  final Widget Function(
    BuildContext context,
    AsyncValue<PianoPlayer> piano,
    VoidCallback retry,
  )
  builder;

  @override
  ConsumerState<PianoAudioScope> createState() => _PianoAudioScopeState();
}

class _PianoAudioScopeState extends ConsumerState<PianoAudioScope> {
  late final AppLifecycleListener _lifecycle;
  PianoPlayer? _player;
  Animation<double>? _routeAnimation;
  bool _inForeground = true;
  bool _isCurrentRoute = true;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _inForeground = state == null || state == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _inForeground = state == AppLifecycleState.resumed;
        _sync();
      },
    );
    ref.listenManual(pianoPlayerProvider, (_, next) {
      _player?.detach(this);
      _player = next.value;
      _sync();
    }, fireImmediately: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Covering the screen changes this as soon as navigation starts.
    _isCurrentRoute = ModalRoute.isCurrentOf(context) ?? true;
    // Going back doesn't: the route's own animation running backwards is the
    // first sign, well before the screen is removed.
    final animation = ModalRoute.of(context)?.animation;
    if (animation != _routeAnimation) {
      _routeAnimation?.removeStatusListener(_onRouteStatus);
      _routeAnimation = animation?..addStatusListener(_onRouteStatus);
    }
    _sync();
  }

  void _onRouteStatus(AnimationStatus status) => _sync();

  bool get _isLeaving => _routeAnimation?.status == AnimationStatus.reverse;

  void _sync() {
    if (_inForeground && _isCurrentRoute && !_isLeaving) {
      _player?.attach(this);
    } else {
      _player?.detach(this);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _player?.detach(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    ref.watch(pianoPlayerProvider),
    () => ref.invalidate(pianoPlayerProvider),
  );
}
