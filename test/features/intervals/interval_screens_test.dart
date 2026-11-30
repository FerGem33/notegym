import 'dart:async';
import 'dart:math';

import 'package:final_proyect/core/audio/audio_engine.dart';
import 'package:final_proyect/core/music/interval.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/exercise/answer_option.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:final_proyect/features/intervals/presentation/interval_round_screen.dart';
import 'package:final_proyect/features/intervals/presentation/intervals_screen.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:final_proyect/features/progress/presentation/results_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_engine.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_profile_repository.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/pump_app.dart';

class Fakes {
  final audio = FakeAudioEngine();
  final progress = FakeProgressRepository();
  final profiles = FakeProfileRepository()
    // The previous unit is completed, so intervals is unlocked.
    ..user = const UserProfile(
      displayName: 'Ana',
      language: 'en',
      unitProgress: {UnitId.accidentals: 3},
    )
    ..publicProfile = emptyPublicProfile;

  void passedRounds(int rounds) {
    final user = UserProfile(
      displayName: 'Ana',
      language: 'en',
      unitProgress: {UnitId.accidentals: 3, UnitId.intervals: rounds},
    );
    profiles.user = user;
    progress.user = user;
  }
}

/// The MIDI number a sample really sounds at, worked out from the recording's
/// name and the playback speed.
double soundingMidi(SampleVoice voice) {
  final name = voice.asset.split('/').last.replaceAll('.wav', '');
  return Pitch.parse(name).midi + 12 * log(voice.speed) / ln2;
}

/// The names on screen, by the number of semitones they stand for.
const names = {
  1: 'Minor 2nd',
  2: 'Major 2nd',
  3: 'Minor 3rd',
  4: 'Major 3rd',
  5: 'Perfect 4th',
  6: 'Tritone',
  7: 'Perfect 5th',
  8: 'Minor 6th',
  9: 'Major 6th',
  10: 'Minor 7th',
  11: 'Major 7th',
  12: 'Octave',
};

const second = Duration(seconds: 1);

Future<Fakes> openIntro(
  WidgetTester tester, {
  Fakes? fakes,
  String language = 'en',
}) async {
  final f = fakes ?? Fakes();
  useDeviceLocale(tester, language);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(384, 830);
  addTearDown(tester.view.reset);
  await pumpApp(
    tester,
    auth: FakeAuthRepository(user: testUser),
    audio: f.audio,
    profiles: f.profiles,
    progress: f.progress,
  );
  await tapText(tester, language == 'en' ? 'Intervals' : 'Intervalos');
  return f;
}

/// Starts a round and lets the first interval play completely.
Future<Fakes> openRound(WidgetTester tester, {Fakes? fakes}) async {
  final f = await openIntro(tester, fakes: fakes);
  await tapText(tester, 'Start round');
  await listen(tester);
  return f;
}

/// Waits through the automatic play and the second note.
Future<void> listen(WidgetTester tester) async {
  await tester.pump(IntervalRoundScreen.autoPlayDelay);
  await tester.pump(second);
  await tester.pump();
}

/// Semitones between the last two notes the engine played.
int heard(Fakes fakes) {
  final plays = fakes.audio.plays;
  final [low, high] = plays.sublist(plays.length - 2);
  final distance = soundingMidi(high) - soundingMidi(low);
  expect(distance, closeTo(distance.round(), 1e-6));
  return distance.round();
}

Finder option(int semitones) => find.byKey(
  ValueKey(
    'option-${MusicInterval.values.firstWhere((i) => i.semitones == semitones).id}',
  ),
);

List<AnswerOption> options(WidgetTester tester) =>
    tester.widgetList<AnswerOption>(find.byType(AnswerOption)).toList();

/// Answers from what was heard: correctly, or with another option on screen.
Future<void> answer(
  WidgetTester tester,
  Fakes fakes, {
  bool right = true,
}) async {
  final correct = names[heard(fakes)]!;
  final label = right
      ? correct
      : options(tester).map((o) => o.label).firstWhere((l) => l != correct);
  await tapFinder(tester, find.widgetWithText(AnswerOption, label));
}

/// Plays a whole round, ending on the results.
Future<void> playRound(
  WidgetTester tester,
  Fakes fakes, {
  int wrongAnswers = 0,
}) async {
  for (var i = 0; i < 10; i++) {
    await answer(tester, fakes, right: i >= wrongAnswers);
    await tapText(tester, i == 9 ? 'See results' : 'Next');
    if (i < 9) await listen(tester);
  }
}

void main() {
  setUp(useEmptyPreferences);

  group('intro', () {
    for (final (rounds, level, count) in [(0, 1, 4), (1, 2, 7), (2, 3, 12)]) {
      testWidgets('after $rounds passing rounds: level $level', (tester) async {
        final fakes = Fakes()..passedRounds(rounds);
        await openIntro(tester, fakes: fakes);

        expect(find.text('Level $level of 3'), findsOneWidget);
        expect(find.text('Passing rounds: $rounds of 3'), findsOneWidget);
        await tapText(tester, 'Start round');
        await listen(tester);
        expect(find.byType(AnswerOption), findsNWidgets(count));
      });
    }

    testWidgets('loads the sounds before a round', (tester) async {
      final fakes = await openIntro(tester);
      expect(fakes.audio.loads, hasLength(1));
      expect(fakes.audio.plays, isEmpty);
    });
  });

  group('sound', () {
    testWidgets('plays two notes automatically, the lower first', (
      tester,
    ) async {
      final fakes = await openIntro(tester);
      await tester.ensureVisible(find.text('Start round'));
      await tester.tap(find.text('Start round'));
      await tester.pump();
      // Nothing yet, so it doesn't sound over the screen transition.
      await tester.pump(const Duration(milliseconds: 300));
      expect(fakes.audio.plays, isEmpty);

      // The delay counts from when the round is ready, a frame or two ago.
      await tester.pump(const Duration(milliseconds: 100));
      expect(fakes.audio.plays, hasLength(1));
      await tester.pump(const Duration(milliseconds: 799));
      expect(fakes.audio.plays, hasLength(1));
      await tester.pump(const Duration(milliseconds: 1));
      expect(fakes.audio.plays, hasLength(2));
      expect(heard(fakes), greaterThan(0));
    });

    testWidgets('in every round, the sound is the marked answer', (
      tester,
    ) async {
      // All twelve, over two rounds.
      final fakes = Fakes()..passedRounds(2);
      await openRound(tester, fakes: fakes);
      final seen = <int>{};
      for (var i = 0; i < 20; i++) {
        final semitones = heard(fakes);
        seen.add(semitones);
        await tapFinder(tester, option(semitones));
        expect(
          find.text("Correct! It's the ${names[semitones]}."),
          findsOneWidget,
          reason: 'question $i, $semitones semitones',
        );
        if (i % 10 == 9) {
          await tapText(tester, 'See results');
          expect(find.text('10 of 10 correct'), findsOneWidget);
          if (i < 19) await tapText(tester, 'Play again');
        } else {
          await tapText(tester, 'Next');
        }
        if (i < 19) await listen(tester);
      }
      expect(seen.length, greaterThan(7));
    });

    testWidgets('replay plays the same notes, before and after answering', (
      tester,
    ) async {
      final fakes = await openRound(tester);
      final first = fakes.audio.plays.toList();

      for (final when in ['before', 'after']) {
        fakes.audio.plays.clear();
        await tapText(tester, 'Replay');
        await tester.pump(second);
        expect(fakes.audio.plays, first, reason: when);
        if (when == 'before') await answer(tester, fakes);
      }
    });

    testWidgets('replaying early cancels the automatic play', (tester) async {
      final fakes = await openIntro(tester);
      await tester.ensureVisible(find.text('Start round'));
      await tester.tap(find.text('Start round'));
      // The screen is up, but the automatic play hasn't happened yet.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Replay'));
      await tester.pump(second * 2);

      expect(fakes.audio.plays, hasLength(2));
    });

    testWidgets('next stops the old interval and plays the new one', (
      tester,
    ) async {
      final fakes = await openRound(tester);
      await answer(tester, fakes);
      await tester.ensureVisible(find.text('Next'));
      await tester.pumpAndSettle();
      fakes.audio.log.clear();

      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(fakes.audio.sounds, ['stop']);
      await listen(tester);
      expect(fakes.audio.sounds.where((s) => s == 'play'), hasLength(2));
    });

    testWidgets('leaving the app silences it; replay works on return', (
      tester,
    ) async {
      final fakes = await openIntro(tester);
      await tapText(tester, 'Start round');
      await tester.pump(IntervalRoundScreen.autoPlayDelay);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump(second * 3);
      expect(fakes.audio.plays, hasLength(1), reason: 'no second note');
      expect(fakes.audio.outputOpen, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tapText(tester, 'Replay');
      await tester.pump(second);
      expect(fakes.audio.plays, hasLength(3));
    });

    testWidgets('without sound there is no round, only retry', (tester) async {
      final fakes = Fakes()..audio.loadFails = true;
      await openIntro(tester, fakes: fakes);
      await tapText(tester, 'Start round');
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load the piano sounds"), findsOneWidget);
      expect(find.byType(AnswerOption), findsNothing);
      expect(find.text('Play without sound'), findsNothing);

      fakes.audio.loadFails = false;
      await tapText(tester, 'Try again');
      await listen(tester);
      expect(find.byType(AnswerOption), findsNWidgets(4));
      expect(fakes.audio.plays, hasLength(2));
    });
  });

  group('feedback', () {
    testWidgets('a wrong answer shows the right one and the chosen one', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final fakes = await openRound(tester);
      final correct = names[heard(fakes)]!;

      await answer(tester, fakes, right: false);

      expect(find.text('Not quite. It was the $correct.'), findsOneWidget);
      final marks = {for (final o in options(tester)) o.label: o.mark};
      expect(marks[correct], AnswerMark.correct);
      expect(
        marks.values.where((mark) => mark == AnswerMark.wrong),
        hasLength(1),
      );
      // Not color alone: icons on the options, and words for screen readers.
      expect(
        find.descendant(
          of: find.widgetWithText(AnswerOption, correct),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('$correct, right answer'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('your answer, wrong')),
        findsOneWidget,
      );
      expect(options(tester).every((o) => o.onPressed == null), isTrue);
      semantics.dispose();
    });

    testWidgets('waits for the player to continue', (tester) async {
      final fakes = await openRound(tester);
      expect(find.text('Next'), findsNothing);
      await answer(tester, fakes);

      await tester.pump(const Duration(minutes: 1));

      expect(find.text('1/10'), findsOneWidget);
      await tapText(tester, 'Next');
      expect(find.text('2/10'), findsOneWidget);
      await listen(tester);
    });

    testWidgets('speaks Spanish', (tester) async {
      await openIntro(tester, language: 'es');
      expect(find.text('Nivel 1 de 3'), findsOneWidget);
      expect(
        // Names can't wrap inside: their spaces don't break.
        find.text('2ª\u00a0mayor · 3ª\u00a0mayor · 5ª\u00a0justa · Octava'),
        findsOneWidget,
      );
      await tapText(tester, 'Empezar ronda');
      await listen(tester);
      await tapText(tester, 'Octava');
      expect(
        find.textContaining(RegExp('¡Correcto!|Incorrecto')),
        findsOneWidget,
      );
      expect(find.text('Siguiente'), findsOneWidget);
    });
  });

  group('results and saving', () {
    testWidgets('saves XP, the unit and the confusions', (tester) async {
      final fakes = await openRound(tester);
      await playRound(tester, fakes, wrongAnswers: 2);

      expect(find.byType(ResultsScreen), findsOneWidget);
      expect(find.text('+26 XP'), findsOneWidget);
      expect(find.text('8 of 10 correct'), findsOneWidget);
      expect(find.text('Accuracy: 80%'), findsOneWidget);
      expect(find.text('Intervals: Passing rounds: 1 of 3'), findsOneWidget);

      final saved = fakes.progress.rounds.single;
      expect(saved.unit, UnitId.intervals);
      expect(saved.answers, hasLength(10));
      for (final (i, given) in saved.answers.indexed) {
        expect(given.skillId, startsWith('interval_'));
        expect(given.correct, i >= 2);
        if (given.correct) {
          expect(given.confusedWith, isNull);
        } else {
          expect(given.confusedWith, isNotNull);
          expect(given.skillId, isNot('interval_${given.confusedWith}'));
        }
      }
      fakes.progress.accept();
      await tester.pumpAndSettle();
      expect(find.text('Progress saved'), findsOneWidget);
    });

    testWidgets('play again moves up a level right after passing', (
      tester,
    ) async {
      final fakes = await openRound(tester);
      expect(find.byType(AnswerOption), findsNWidgets(4));
      // The live profile still says 0: the fresh result must count already.
      await playRound(tester, fakes);

      await tapText(tester, 'Play again');
      await listen(tester);

      expect(find.byType(AnswerOption), findsNWidgets(7));
      expect(find.text('1/10'), findsOneWidget);
    });

    testWidgets('a failed round stays on the same level', (tester) async {
      final fakes = await openRound(tester);
      await playRound(tester, fakes, wrongAnswers: 3);
      expect(find.textContaining('To count toward the unit'), findsOneWidget);

      await tapText(tester, 'Play again');
      await listen(tester);

      expect(find.byType(AnswerOption), findsNWidgets(4));
    });

    for (final (way, leave) in <(String, Future<void> Function(WidgetTester))>[
      ('close button', (tester) => tester.tap(find.byType(CloseButton))),
      ('system back', (tester) => tester.binding.handlePopRoute()),
    ]) {
      testWidgets('the $way asks first; quitting saves nothing', (
        tester,
      ) async {
        final fakes = await openRound(tester);
        await answer(tester, fakes);

        await leave(tester);
        await tester.pumpAndSettle();
        expect(find.text('Quit this round?'), findsOneWidget);
        await tapText(tester, 'Keep playing');
        expect(find.byType(IntervalRoundScreen), findsOneWidget);
        expect(find.text('Next'), findsOneWidget);

        await leave(tester);
        await tester.pumpAndSettle();
        fakes.audio.log.clear();
        await tapText(tester, 'Quit');

        expect(find.byType(IntervalsScreen), findsOneWidget);
        expect(fakes.progress.rounds, isEmpty);
        expect(containerOf(tester).read(lastRoundProvider), isNull);
        expect(fakes.audio.sounds, isNot(contains('play')));
      });
    }

    testWidgets('quitting before the first note stays silent', (tester) async {
      final fakes = await openIntro(tester);
      await tester.ensureVisible(find.text('Start round'));
      await tester.tap(find.text('Start round'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      await tester.pump(second * 2);

      expect(find.text('Quit this round?'), findsOneWidget);
      expect(fakes.audio.plays, isEmpty);
    });

    testWidgets('leaving while sounds load needs no confirmation', (
      tester,
    ) async {
      final fakes = Fakes()..audio.loadGate = Completer();
      await openIntro(tester, fakes: fakes);
      await tester.ensureVisible(find.text('Start round'));
      await tester.tap(find.text('Start round'));
      await tester.pump();
      await tester.pump(second);

      await tester.tap(find.byType(CloseButton));
      await tester.pump();
      await tester.pump(second);

      expect(find.text('Quit this round?'), findsNothing);
      expect(find.byType(IntervalsScreen), findsOneWidget);
    });

    testWidgets('system back from the intro returns to Learn', (tester) async {
      await openIntro(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });
}
