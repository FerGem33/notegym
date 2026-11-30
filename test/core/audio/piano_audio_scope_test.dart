import 'dart:async';

import 'package:final_proyect/core/audio/audio_providers.dart';
import 'package:final_proyect/core/audio/piano_audio_scope.dart';
import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_engine.dart';
import '../../helpers/localized_host.dart';

final _c4 = Pitch.parse('C4');

class _Harness {
  final engine = FakeAudioEngine();
  PianoPlayer? player;
  AsyncValue<PianoPlayer>? state;
  VoidCallback? retry;

  /// A sequence that is still running unless something stops it.
  void startSequence() => expect(
    player!.playSequence([_c4, _c4], interval: const Duration(seconds: 5)),
    isTrue,
  );
}

Future<_Harness> _open(WidgetTester tester, {_Harness? harness}) async {
  final h = harness ?? _Harness();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [audioEngineProvider.overrideWithValue(h.engine)],
      child: localizedHost(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  body: PianoAudioScope(
                    builder: (context, piano, retry) {
                      h.state = piano;
                      h.player = piano.value;
                      h.retry = retry;
                      return const Text('piano screen');
                    },
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return h;
}

Future<void> _lifecycle(WidgetTester tester, AppLifecycleState state) async {
  tester.binding.handleAppLifecycleStateChanged(state);
  await tester.pump();
}

/// The sequence's second note never arrives.
Future<void> _expectSilenced(WidgetTester tester, _Harness h) async {
  expect(h.engine.log, contains('stop'));
  final played = h.engine.plays.length;
  await tester.pump(const Duration(seconds: 10));
  expect(h.engine.plays, hasLength(played));
  expect(h.engine.outputOpen, isFalse);
}

void main() {
  testWidgets('preloads every sample when the screen opens', (tester) async {
    final h = await _open(tester);

    expect(h.engine.loads.single, hasLength(17));
    expect(h.engine.outputOpen, isTrue);
    expect(h.player!.isActive, isTrue);
  });

  for (final (way, goBack) in <(String, void Function(NavigatorState))>[
    ('pop', (navigator) => navigator.pop()),
    ('the system back button', (navigator) => unawaited(navigator.maybePop())),
  ]) {
    testWidgets('$way stops sound as soon as navigation starts', (
      tester,
    ) async {
      final h = await _open(tester);
      h.startSequence();
      h.engine.log.clear();

      goBack(tester.state<NavigatorState>(find.byType(Navigator)));
      await tester.pump();

      // Still on screen, animating out.
      expect(find.text('piano screen'), findsOneWidget);
      expect(h.engine.log, contains('stop'));
      await tester.pumpAndSettle();
      await _expectSilenced(tester, h);
    });
  }

  testWidgets('a cancelled back gesture allows sound again', (tester) async {
    final h = await _open(tester);
    final player = h.player!;
    final route = ModalRoute.of(tester.element(find.text('piano screen')))!;
    // What a predictive back gesture does to the route's animation.
    final controller = route.animation! as ProxyAnimation;
    final transition = controller.parent! as AnimationController;

    unawaited(transition.reverse());
    await tester.pump(const Duration(milliseconds: 50));
    expect(player.playNote(_c4), isFalse);

    unawaited(transition.forward());
    await tester.pumpAndSettle();
    expect(player.playNote(_c4), isTrue);
  });

  for (final replace in [false, true]) {
    testWidgets(
      '${replace ? 'replacing' : 'covering'} the screen stops sound',
      (tester) async {
        final h = await _open(tester);
        h.startSequence();
        h.engine.log.clear();

        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        final next = MaterialPageRoute<void>(builder: (_) => const Scaffold());
        unawaited(
          replace ? navigator.pushReplacement(next) : navigator.push(next),
        );
        await tester.pumpAndSettle();

        await _expectSilenced(tester, h);
      },
    );
  }

  testWidgets('a dialog stops sound, and closing it allows it again', (
    tester,
  ) async {
    final h = await _open(tester);
    final player = h.player!;
    h.startSequence();
    h.engine.log.clear();

    unawaited(
      showDialog<void>(
        context: tester.element(find.text('piano screen')),
        builder: (_) => const AlertDialog(content: Text('dialog')),
      ),
    );
    await tester.pumpAndSettle();
    await _expectSilenced(tester, h);
    expect(player.playNote(_c4), isFalse);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(player.playNote(_c4), isTrue);
  });

  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    testWidgets('${state.name} stops sound until resumed', (tester) async {
      final h = await _open(tester);
      final player = h.player!;
      h.startSequence();
      h.engine.log.clear();
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );

      // The states are entered in order, as on Android.
      for (final step in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        await _lifecycle(tester, step);
        if (step == state) break;
      }

      expect(player.playNote(_c4), isFalse);
      await _expectSilenced(tester, h);

      for (final step in [
        if (state == AppLifecycleState.paused) AppLifecycleState.hidden,
        if (state != AppLifecycleState.inactive) AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        await _lifecycle(tester, step);
      }
      expect(player.playNote(_c4), isTrue);
    });
  }

  testWidgets('samples that finish loading in the background stay silent', (
    tester,
  ) async {
    final h = _Harness()..engine.loadGate = Completer();
    await _open(tester, harness: h);
    expect(h.state!.isLoading, isTrue);
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );

    await _lifecycle(tester, AppLifecycleState.inactive);
    h.engine.loadGate!.complete();
    await tester.pump();
    await tester.pump();

    expect(h.player!.isActive, isFalse);
    expect(h.engine.outputOpen, isFalse);
  });

  testWidgets('leaving while loading is safe', (tester) async {
    final h = _Harness()..engine.loadGate = Completer();
    await _open(tester, harness: h);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    h.engine.loadGate!.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(h.engine.outputOpen, isFalse);
  });

  testWidgets('a load failure can be retried', (tester) async {
    final h = _Harness()..engine.loadFails = true;
    await _open(tester, harness: h);
    expect(h.state!.hasError, isTrue);
    expect(h.player, isNull);

    // No automatic retries behind the user's back.
    await tester.pump(const Duration(minutes: 1));
    expect(h.engine.loads, hasLength(1));

    h.engine.loadFails = false;
    h.retry!();
    await tester.pumpAndSettle();

    expect(h.engine.loads, hasLength(2));
    expect(h.player!.playNote(_c4), isTrue);
  });
}
