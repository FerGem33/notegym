import 'dart:async';
import 'dart:math';

import 'package:final_proyect/core/audio/audio_engine.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/exercise/answer_option.dart';
import 'package:final_proyect/core/widgets/exercise/ear_round_flow.dart';
import 'package:final_proyect/features/chords/presentation/chord_round_screen.dart';
import 'package:final_proyect/features/chords/presentation/chords_screen.dart';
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
    ..user = emptyUser
    ..publicProfile = emptyPublicProfile;
}

/// The MIDI number a sample really sounds at, worked out from the recording's
/// name and the playback speed.
double soundingMidi(SampleVoice voice) {
  final name = voice.asset.split('/').last.replaceAll('.wav', '');
  return Pitch.parse(name).midi + 12 * log(voice.speed) / ln2;
}

/// The names on screen, by each triad's two upper distances from its lowest
/// note, from music theory rather than the app's own table.
const names = {
  '4 7': 'Major',
  '3 7': 'Minor',
  '3 6': 'Diminished',
  '4 8': 'Augmented',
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
  await tapText(tester, language == 'en' ? 'Chords' : 'Acordes');
  return f;
}

Future<Fakes> openRound(WidgetTester tester, {Fakes? fakes}) async {
  final f = await openIntro(tester, fakes: fakes);
  await tapText(tester, 'Start round');
  await listen(tester);
  return f;
}

/// Waits through the automatic play.
Future<void> listen(WidgetTester tester) async {
  await tester.pump(EarRoundFlow.autoPlayDelay);
  await tester.pump();
}

/// The quality of the last chord the engine played, worked out by ear, so to
/// speak: from the pitches that sounded.
String heard(Fakes fakes) {
  final notes = fakes.audio.chords.last.map(soundingMidi).toList()..sort();
  expect(notes, hasLength(3));
  final distances = [for (final note in notes.skip(1)) note - notes.first];
  for (final distance in distances) {
    expect(distance, closeTo(distance.round(), 1e-6));
  }
  return names[distances.map((d) => d.round()).join(' ')]!;
}

List<AnswerOption> options(WidgetTester tester) =>
    tester.widgetList<AnswerOption>(find.byType(AnswerOption)).toList();

Future<void> choose(WidgetTester tester, String label) =>
    tapFinder(tester, find.widgetWithText(AnswerOption, label));

Future<void> answer(
  WidgetTester tester,
  Fakes fakes, {
  bool right = true,
}) async {
  final correct = heard(fakes);
  await choose(
    tester,
    right ? correct : names.values.firstWhere((name) => name != correct),
  );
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
    testWidgets('shows the four qualities and loads the sounds', (
      tester,
    ) async {
      final fakes = await openIntro(tester);

      expect(
        find.text('Major · Minor · Diminished · Augmented'),
        findsOneWidget,
      );
      expect(find.text('Passing rounds: 0 of 3'), findsOneWidget);
      expect(fakes.audio.loads, hasLength(1));
      expect(fakes.audio.chords, isEmpty);
    });

    testWidgets('shows a completed unit', (tester) async {
      final fakes = Fakes()
        ..profiles.user = const UserProfile(
          displayName: 'Ana',
          language: 'en',
          unitProgress: {UnitId.chords: 3},
        );
      await openIntro(tester, fakes: fakes);

      expect(find.text('Completed'), findsOneWidget);
    });

    testWidgets('without a profile, practice is still possible', (
      tester,
    ) async {
      final fakes = Fakes()..profiles.user = null;
      await openIntro(tester, fakes: fakes);

      expect(find.textContaining('Passing rounds'), findsNothing);
      await tapText(tester, 'Start round');
      await listen(tester);
      expect(find.byType(AnswerOption), findsNWidgets(4));
    });
  });

  group('sound', () {
    testWidgets('plays the three notes together, after a short wait', (
      tester,
    ) async {
      final fakes = await openIntro(tester);
      await tester.ensureVisible(find.text('Start round'));
      await tester.tap(find.text('Start round'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(fakes.audio.chords, isEmpty);

      await tester.pump(const Duration(milliseconds: 100));

      expect(fakes.audio.chords.single, hasLength(3));
      // One call to the engine, not three notes one by one.
      await tester.pump(second * 2);
      expect(fakes.audio.chords, hasLength(1));
      expect(fakes.audio.sounds, isNot(contains('play')));
    });

    testWidgets('in every round, the sound is the marked answer', (
      tester,
    ) async {
      final fakes = await openRound(tester);
      final seen = <String>{};
      for (var i = 0; i < 20; i++) {
        final quality = heard(fakes);
        seen.add(quality);
        await choose(tester, quality);
        expect(
          find.text('Correct! The chord is ${quality.toLowerCase()}.'),
          findsOneWidget,
          reason: 'question $i, $quality',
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
      expect(seen, names.values.toSet());
    });

    testWidgets('replay plays the same chord, before and after answering', (
      tester,
    ) async {
      final fakes = await openRound(tester);
      final first = fakes.audio.chords.single;

      for (final when in ['before', 'after']) {
        fakes.audio.chords.clear();
        await tapText(tester, 'Replay');
        expect(fakes.audio.chords, [first], reason: when);
        if (when == 'before') await answer(tester, fakes);
      }
    });

    testWidgets('next stops the old chord and plays the new one', (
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
      expect(fakes.audio.chords, hasLength(2));
    });

    testWidgets('leaving the app silences it; replay works on return', (
      tester,
    ) async {
      final fakes = await openRound(tester);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      fakes.audio.log.clear();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(fakes.audio.sounds, ['stop']);
      expect(fakes.audio.outputOpen, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tapText(tester, 'Replay');
      expect(fakes.audio.chords, hasLength(2));
    });

    testWidgets('without sound there is no round, only retry', (tester) async {
      final fakes = Fakes()..audio.loadFails = true;
      await openIntro(tester, fakes: fakes);
      await tapText(tester, 'Start round');

      expect(find.text("Couldn't load the piano sounds"), findsOneWidget);
      expect(find.byType(AnswerOption), findsNothing);

      fakes.audio.loadFails = false;
      await tapText(tester, 'Try again');
      await listen(tester);
      expect(find.byType(AnswerOption), findsNWidgets(4));
      expect(fakes.audio.chords, hasLength(1));
    });
  });

  group('feedback', () {
    testWidgets('a wrong answer shows the right one and the chosen one', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final fakes = await openRound(tester);
      final correct = heard(fakes);

      await answer(tester, fakes, right: false);

      expect(
        find.text('Not quite. The chord was ${correct.toLowerCase()}.'),
        findsOneWidget,
      );
      final marks = {for (final o in options(tester)) o.label: o.mark};
      expect(marks[correct], AnswerMark.correct);
      expect(marks.values.where((m) => m == AnswerMark.wrong), hasLength(1));
      expect(marks.values.where((m) => m == AnswerMark.faded), hasLength(2));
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
      expect(
        find.text('Mayor · Menor · Disminuido · Aumentado'),
        findsOneWidget,
      );
      await tapText(tester, 'Empezar ronda');
      await listen(tester);
      expect(find.text('¿Qué tipo de acorde es?'), findsOneWidget);

      await choose(tester, 'Aumentado');

      expect(
        find.textContaining(RegExp('El acorde (es|era) [a-z]+\\.')),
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
      expect(find.text('Chords: Passing rounds: 1 of 3'), findsOneWidget);

      final saved = fakes.progress.rounds.single;
      expect(saved.unit, UnitId.chords);
      expect(saved.answers, hasLength(10));
      for (final (i, given) in saved.answers.indexed) {
        expect(given.skillId, matches(r'^chord_(maj|min|dim|aug)$'));
        expect(given.correct, i >= 2);
        if (given.correct) {
          expect(given.confusedWith, isNull);
        } else {
          expect(given.confusedWith, isIn(['maj', 'min', 'dim', 'aug']));
          expect(given.skillId, isNot('chord_${given.confusedWith}'));
        }
      }
      fakes.progress.accept();
      await tester.pumpAndSettle();
      expect(find.text('Progress saved'), findsOneWidget);
    });

    testWidgets('play again starts a new chord round', (tester) async {
      final fakes = await openRound(tester);
      await playRound(tester, fakes);

      await tapText(tester, 'Play again');
      await listen(tester);

      expect(find.byType(ChordRoundScreen), findsOneWidget);
      expect(find.text('1/10'), findsOneWidget);
      expect(find.text('Next'), findsNothing);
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
        expect(find.byType(ChordRoundScreen), findsOneWidget);

        await leave(tester);
        await tester.pumpAndSettle();
        fakes.audio.log.clear();
        await tapText(tester, 'Quit');

        expect(find.byType(ChordsScreen), findsOneWidget);
        expect(fakes.progress.rounds, isEmpty);
        expect(containerOf(tester).read(lastRoundProvider), isNull);
        expect(fakes.audio.sounds, isNot(contains('chord')));
      });
    }

    testWidgets('quitting before the chord stays silent', (tester) async {
      final fakes = await openIntro(tester);
      await tester.ensureVisible(find.text('Start round'));
      await tester.tap(find.text('Start round'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      await tester.pump(second * 2);

      expect(find.text('Quit this round?'), findsOneWidget);
      expect(fakes.audio.chords, isEmpty);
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
      expect(find.byType(ChordsScreen), findsOneWidget);
    });
  });
}
