import 'dart:async';

import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/piano/piano_keyboard.dart';
import 'package:final_proyect/core/widgets/staff/staff_view.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/note_reading/presentation/note_reading_screen.dart';
import 'package:final_proyect/features/note_reading/presentation/note_round_screen.dart';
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
    // The two clefs are completed, so all three reading lessons are unlocked.
    ..user = const UserProfile(
      displayName: 'Ana',
      language: 'en',
      unitProgress: {UnitId.treble: 3, UnitId.bass: 3},
    )
    ..publicProfile = emptyPublicProfile;
}

Future<Fakes> openLesson(
  WidgetTester tester, {
  String lesson = 'Treble clef',
  Fakes? fakes,
}) async {
  final f = fakes ?? Fakes();
  useDeviceLocale(tester, 'en');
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
  // Home opens the lesson's introduction.
  await tapText(tester, lesson);
  return f;
}

/// A running round never "settles": its clock keeps changing the screen.
Future<void> pass(WidgetTester tester, Duration time) async {
  const step = Duration(milliseconds: 100);
  for (var done = Duration.zero; done < time; done += step) {
    await tester.pump(step);
  }
}

Future<Fakes> openRound(
  WidgetTester tester, {
  String content = 'Treble clef',
  Fakes? fakes,
}) async {
  final f = await openLesson(tester, lesson: content, fakes: fakes);
  await tester.ensureVisible(find.text('Start round'));
  await tester.pump();
  await tester.tap(find.text('Start round'));
  await pass(tester, const Duration(seconds: 1));
  return f;
}

StaffView staff(WidgetTester tester) => tester.widget(find.byType(StaffView));
PianoKeyboard piano(WidgetTester tester) =>
    tester.widget(find.byType(PianoKeyboard));
ReadingQuestion questionOnScreen(WidgetTester tester) =>
    ReadingQuestion(staff(tester).clef, staff(tester).note!);

/// The key on the one-octave piano for the right or a wrong answer.
int keyMidi(WidgetTester tester, {bool right = true}) =>
    60 + (questionOnScreen(tester).keyClass + (right ? 0 : 1)) % 12;

Future<void> answer(WidgetTester tester, {bool right = true}) async {
  final key = find.byKey(
    ValueKey('piano-key-${keyMidi(tester, right: right)}'),
  );
  final rect = tester.getRect(key);
  // Low on white keys, below the black ones.
  await tester.tapAt(Offset(rect.center.dx, rect.bottom - 8));
  await tester.pump();
}

/// Answers correctly [count] times, waiting for each new note.
Future<void> answerMany(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await answer(tester);
    await pass(tester, const Duration(milliseconds: 700));
  }
}

Future<void> finishRound(WidgetTester tester) async {
  await pass(tester, const Duration(seconds: 61));
  await tester.pump(const Duration(seconds: 1));
}

String clock(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((text) => text.data ?? '')
    .firstWhere((text) => RegExp(r'^\d:\d\d$').hasMatch(text));

Future<void> lifecycle(WidgetTester tester, AppLifecycleState state) async {
  tester.binding.handleAppLifecycleStateChanged(state);
  await tester.pump();
}

void main() {
  setUp(useEmptyPreferences);

  group('lesson', () {
    testWidgets('shows live progress and the unit', (tester) async {
      final fakes = Fakes()
        ..profiles.user = const UserProfile(
          displayName: 'Ana',
          language: 'en',
          totalXp: 120,
          streakCount: 4,
          lastPracticeDate: '2026-11-27',
          dailyDate: '2026-11-28',
          dailyXp: 30,
          unitProgress: {UnitId.treble: 3, UnitId.bass: 1},
        );
      await openLesson(tester, lesson: 'Bass clef', fakes: fakes);

      expect(find.text('120 XP'), findsOneWidget);
      expect(find.text('4-day streak'), findsOneWidget);
      expect(find.text('Today: 30 of 50 XP'), findsOneWidget);
      expect(find.text('Notes from E2 to C4'), findsOneWidget);
      expect(find.text('Passing rounds: 1 of 3'), findsOneWidget);
    });

    testWidgets('loads the sounds before a round', (tester) async {
      final fakes = await openLesson(tester);
      expect(fakes.audio.loads, hasLength(1));
    });

    testWidgets('the first lesson is open without a profile', (tester) async {
      final fakes = Fakes()..profiles.user = null;
      await openLesson(tester, fakes: fakes);

      expect(find.text('No progress yet'), findsOneWidget);
      expect(find.textContaining('Passing rounds'), findsNothing);
      expect(find.text('Start round'), findsOneWidget);
    });

    testWidgets('a progress error can be retried', (tester) async {
      final fakes = Fakes()..profiles.watchFails = true;
      await openLesson(tester, fakes: fakes);
      expect(find.text("Couldn't load your progress"), findsOneWidget);

      fakes.profiles.watchFails = false;
      await tapText(tester, 'Try again');
      expect(find.text('0 XP'), findsOneWidget);
    });
  });

  group('round', () {
    testWidgets('each content asks its own notes', (tester) async {
      for (final (title, content) in [
        ('Treble clef', ReadingContent.treble),
        ('Bass clef', ReadingContent.bass),
        ('Accidentals', ReadingContent.accidentals),
      ]) {
        final fakes = await openRound(tester, content: title);
        for (var i = 0; i < 5; i++) {
          expect(content.questions, contains(questionOnScreen(tester)));
          await answer(tester);
          await pass(tester, const Duration(milliseconds: 700));
        }
        await finishRound(tester);
        expect(fakes.progress.rounds.single.unit, content.unit);
        expect(find.text('5 of 5 correct'), findsOneWidget);
      }
    });

    testWidgets('one fixed octave, even in landscape', (tester) async {
      await openRound(tester, content: 'Bass clef');
      expect(piano(tester).lowest, Pitch.parse('C4'));
      expect(piano(tester).whiteKeys, 7);

      tester.view.physicalSize = const Size(830, 384);
      await pass(tester, const Duration(seconds: 1));
      expect(piano(tester).whiteKeys, 7);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keys sound in the octave of the written note', (tester) async {
      final fakes = await openRound(tester, content: 'Bass clef');
      for (final right in [true, false, true]) {
        final question = questionOnScreen(tester);
        final pressed = Pitch.fromMidi(keyMidi(tester, right: right));
        fakes.audio.plays.clear();

        await answer(tester, right: right);

        final expected = question.soundFor(pressed);
        expect(expected.octave, question.pitch.octave);
        expect(fakes.audio.plays, [PianoSamples.voiceFor(expected)]);
        if (right) {
          // Exactly the note on the staff.
          expect(expected.midi, question.pitch.midi);
        }
        await pass(tester, const Duration(seconds: 2));
      }
      await finishRound(tester);
    });

    testWidgets('releasing a key fades its note', (tester) async {
      final fakes = await openRound(tester);
      await answer(tester);
      await pass(tester, const Duration(seconds: 1));
      expect(fakes.audio.fades, [0]);
      await finishRound(tester);
    });

    testWidgets('right answers: text, icon, color and highlighted key', (
      tester,
    ) async {
      await openRound(tester);
      final first = questionOnScreen(tester);
      final midi = keyMidi(tester);

      await answer(tester);

      expect(find.textContaining("Correct! It's"), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(piano(tester).highlighted, {midi});
      expect(find.text('Correct: 1 · In a row: 1'), findsOneWidget);
      await pass(tester, const Duration(milliseconds: 700));
      expect(questionOnScreen(tester), isNot(first));
      expect(piano(tester).highlighted, isEmpty);
      await finishRound(tester);
    });

    testWidgets('wrong answers show the right one for longer', (tester) async {
      await openRound(tester);
      final first = questionOnScreen(tester);
      final right = keyMidi(tester);

      await answer(tester, right: false);

      expect(find.textContaining('Not quite. It was'), findsOneWidget);
      expect(find.byIcon(Icons.cancel), findsOneWidget);
      expect(piano(tester).highlighted, {right});
      await pass(tester, const Duration(milliseconds: 1200));
      expect(questionOnScreen(tester), first);
      await pass(tester, const Duration(milliseconds: 600));
      expect(questionOnScreen(tester), isNot(first));
      await finishRound(tester);
    });

    testWidgets('backgrounding pauses, hides the note and waits', (
      tester,
    ) async {
      final fakes = await openRound(tester);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await pass(tester, const Duration(seconds: 10));
      final before = clock(tester);

      await lifecycle(tester, AppLifecycleState.inactive);
      await lifecycle(tester, AppLifecycleState.hidden);
      await lifecycle(tester, AppLifecycleState.paused);
      await pass(tester, const Duration(seconds: 90));
      await lifecycle(tester, AppLifecycleState.hidden);
      await lifecycle(tester, AppLifecycleState.inactive);
      await lifecycle(tester, AppLifecycleState.resumed);
      await pass(tester, const Duration(seconds: 5));

      // Back in the app, still paused until the player resumes.
      expect(find.text('Paused'), findsOneWidget);
      expect(find.byType(StaffView), findsNothing);
      expect(piano(tester).enabled, isFalse);
      expect(clock(tester), before);
      expect(fakes.progress.rounds, isEmpty);

      await tester.tap(find.text('Resume'));
      await pass(tester, const Duration(seconds: 3));
      expect(find.byType(StaffView), findsOneWidget);
      expect(clock(tester), isNot(before));
      await finishRound(tester);
    });

    for (final (way, leave) in <(String, Future<void> Function(WidgetTester))>[
      ('close button', (tester) => tester.tap(find.byType(CloseButton))),
      ('system back', (tester) => tester.binding.handlePopRoute()),
    ]) {
      testWidgets('the $way asks first; quitting saves nothing', (
        tester,
      ) async {
        final fakes = await openRound(tester);
        await answerMany(tester, 3);
        final before = clock(tester);

        await leave(tester);
        await pass(tester, const Duration(seconds: 1));
        expect(find.text('Quit this round?'), findsOneWidget);
        // The clock waits for the decision.
        await pass(tester, const Duration(seconds: 20));
        expect(clock(tester), before);

        await tester.tap(find.text('Keep playing'));
        await pass(tester, const Duration(seconds: 3));
        expect(find.byType(NoteRoundScreen), findsOneWidget);
        expect(clock(tester), isNot(before));

        await leave(tester);
        await pass(tester, const Duration(seconds: 1));
        await tester.tap(find.text('Quit'));
        await tester.pumpAndSettle();

        expect(find.byType(NoteReadingScreen), findsOneWidget);
        await tester.pump(const Duration(minutes: 2));
        expect(fakes.progress.rounds, isEmpty);
        expect(containerOf(tester).read(lastRoundProvider), isNull);
      });
    }

    testWidgets('leaving before it starts needs no confirmation', (
      tester,
    ) async {
      final fakes = Fakes()..audio.loadGate = Completer();
      await openLesson(tester, fakes: fakes);
      await tester.tap(find.text('Start round'));
      await pass(tester, const Duration(seconds: 2));
      expect(find.byType(StaffView), findsNothing);

      await tester.tap(find.byType(CloseButton));
      await pass(tester, const Duration(seconds: 1));

      expect(find.text('Quit this round?'), findsNothing);
      expect(find.byType(NoteReadingScreen), findsOneWidget);
    });

    testWidgets('if sounds fail, retry or play silently', (tester) async {
      final fakes = Fakes()..audio.loadFails = true;
      await openRound(tester, fakes: fakes);
      expect(find.text("Couldn't load the piano sounds"), findsOneWidget);
      // The clock hasn't started.
      expect(find.byType(StaffView), findsNothing);

      await tester.ensureVisible(find.text('Play without sound'));
      await tester.tap(find.text('Play without sound'));
      await pass(tester, const Duration(seconds: 1));
      await answerMany(tester, 2);
      await finishRound(tester);

      expect(fakes.audio.plays, isEmpty);
      expect(fakes.progress.rounds.single.correct, 2);
    });
  });

  group('results and saving', () {
    testWidgets('score, accuracy, XP, bonus and unit; synced', (tester) async {
      final fakes = await openRound(tester);
      await answerMany(tester, 12);
      await finishRound(tester);

      expect(find.byType(ResultsScreen), findsOneWidget);
      expect(find.text('+34 XP'), findsOneWidget);
      expect(find.text('Includes a 10 XP accuracy bonus'), findsOneWidget);
      expect(find.text('12 of 12 correct'), findsOneWidget);
      expect(find.text('Accuracy: 100%'), findsOneWidget);
      expect(find.text('Treble clef: Passing rounds: 1 of 3'), findsOneWidget);
      expect(fakes.progress.rounds, hasLength(1));
      expect(fakes.progress.times.single, DateTime(2026, 11, 28, 12));

      fakes.progress.accept();
      await tester.pumpAndSettle();
      expect(find.text('Progress saved'), findsOneWidget);
    });

    testWidgets('offline: results at once, synced later', (tester) async {
      final fakes = await openRound(tester);
      await answerMany(tester, 2);
      await finishRound(tester);
      // The server hasn't answered, but the results are all here.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(find.text('+4 XP'), findsOneWidget);
      expect(
        find.text("Saved on this phone. It will sync when you're online."),
        findsOneWidget,
      );
      expect(find.textContaining('To count toward the unit'), findsOneWidget);

      fakes.progress.accept();
      await tester.pumpAndSettle();
      expect(find.text('Progress saved'), findsOneWidget);
    });

    testWidgets('a rejected save can be retried', (tester) async {
      final fakes = await openRound(tester);
      await answerMany(tester, 1);
      await finishRound(tester);

      fakes.progress.reject();
      await tester.pumpAndSettle();
      expect(find.text("Couldn't save this round."), findsOneWidget);

      await tapText(tester, 'Try again');
      expect(fakes.progress.rounds, hasLength(2));
      fakes.progress.accept();
      await tester.pumpAndSettle();
      expect(find.text('Progress saved'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('a save that cannot be prepared can be retried', (
      tester,
    ) async {
      final fakes = Fakes()..progress.failure = DataFailure.network;
      await openRound(tester, fakes: fakes);
      await answerMany(tester, 1);
      await finishRound(tester);
      expect(find.text("Couldn't save this round."), findsOneWidget);

      fakes.progress.failure = null;
      await tapText(tester, 'Try again');
      expect(fakes.progress.rounds, hasLength(1));
    });

    testWidgets('a round without answers saves nothing', (tester) async {
      final fakes = await openRound(tester);
      await finishRound(tester);

      expect(find.text('+0 XP'), findsOneWidget);
      expect(find.text('No answers, so nothing was saved.'), findsOneWidget);
      expect(fakes.progress.rounds, isEmpty);
    });

    testWidgets('play again starts a fresh round; back returns', (
      tester,
    ) async {
      await openRound(tester, content: 'Bass clef');
      await answerMany(tester, 3);
      await finishRound(tester);

      await tester.ensureVisible(find.text('Play again'));
      await tester.tap(find.text('Play again'));
      await pass(tester, const Duration(seconds: 2));

      expect(find.byType(NoteRoundScreen), findsOneWidget);
      expect(find.text('Correct: 0 · In a row: 0'), findsOneWidget);
      expect(staff(tester).clef.name, 'bass');
      expect(clock(tester), isNot('0:00'));
      await finishRound(tester);

      await tapText(tester, 'Back to Learn');
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('system back from results goes to the lesson', (tester) async {
      await openRound(tester);
      await finishRound(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(NoteReadingScreen), findsOneWidget);
    });

    testWidgets('another account never sees the results', (tester) async {
      await openRound(tester);
      await answerMany(tester, 1);
      await finishRound(tester);
      expect(containerOf(tester).read(lastRoundProvider), isNotNull);

      final auth = containerOf(
        tester,
      ).read(authRepositoryProvider) as FakeAuthRepository;
      auth.emit(null);
      await tester.pumpAndSettle();

      expect(containerOf(tester).read(lastRoundProvider), isNull);
    });

    testWidgets('results without a round offer a way back', (tester) async {
      await openLesson(tester);
      routerOf(tester).go(Routes.results);
      await tester.pumpAndSettle();

      expect(find.text('No results yet'), findsOneWidget);
    });
  });
}
