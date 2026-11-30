import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/core/widgets/piano/piano_keyboard.dart';
import 'package:final_proyect/core/widgets/staff/staff_view.dart';
import 'package:final_proyect/features/home/presentation/daily_challenge_card.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:final_proyect/features/home/presentation/lesson_card.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/note_reading/presentation/note_reading_screen.dart';
import 'package:final_proyect/features/note_reading/presentation/note_round_screen.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/lesson_path.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:final_proyect/features/progress/presentation/results_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_profile_repository.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/pump_app.dart';

UserProfile _user({
  int totalXp = 0,
  int streak = 0,
  String? lastPractice,
  int dailyXp = 0,
  String? dailyDate,
  String? challengeDate,
  Map<UnitId, int> units = const {},
}) => UserProfile(
  displayName: 'Ana',
  language: 'en',
  totalXp: totalXp,
  streakCount: streak,
  lastPracticeDate: lastPractice,
  dailyXp: dailyXp,
  dailyDate: dailyDate,
  challengeDate: challengeDate,
  unitProgress: units,
);

class Fakes {
  final progress = FakeProgressRepository();
  final profiles = FakeProfileRepository()
    ..user = emptyUser
    ..publicProfile = emptyPublicProfile;

  /// Today for the app. Change it to move to another day.
  DateTime now = DateTime(2026, 11, 28, 12);
}

Future<Fakes> openHome(
  WidgetTester tester, {
  Fakes? fakes,
  String language = 'en',
}) async {
  final f = fakes ?? Fakes();
  useDeviceLocale(tester, language);
  // Tall enough for the whole path.
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(384, 1600);
  addTearDown(tester.view.reset);
  await pumpApp(
    tester,
    auth: FakeAuthRepository(user: testUser),
    profiles: f.profiles,
    progress: f.progress,
    clock: () => f.now,
  );
  return f;
}

Finder _lesson(UnitId unit) => find.byKey(ValueKey('lesson-${unit.name}'));

LessonStatus _status(WidgetTester tester, UnitId unit) =>
    tester.widget<LessonCard>(_lesson(unit)).status;

List<LessonStatus> _statuses(WidgetTester tester) => [
  for (final unit in UnitId.values) _status(tester, unit),
];

/// A running round never "settles": its clock keeps changing the screen.
Future<void> _pass(WidgetTester tester, Duration time) async {
  const step = Duration(milliseconds: 100);
  for (var done = Duration.zero; done < time; done += step) {
    await tester.pump(step);
  }
}

Future<void> _answerCorrectly(WidgetTester tester) async {
  final staff = tester.widget<StaffView>(find.byType(StaffView));
  final question = ReadingQuestion(staff.clef, staff.note!);
  final rect = tester.getRect(
    find.byKey(ValueKey('piano-key-${60 + question.keyClass}')),
  );
  await tester.tapAt(Offset(rect.center.dx, rect.bottom - 8));
  await tester.pump();
}

void main() {
  setUp(useEmptyPreferences);

  group('lesson path', () {
    testWidgets('a new account: only the first lesson is open', (tester) async {
      await openHome(tester);

      expect(_statuses(tester), [
        LessonStatus.current,
        ...List.filled(4, LessonStatus.locked),
      ]);
      expect(find.text('Continue here'), findsOneWidget);
      expect(find.text('Complete Treble clef to unlock'), findsOneWidget);
      expect(find.text('Complete Intervals to unlock'), findsOneWidget);
    });

    testWidgets('tapping a locked lesson opens nothing', (tester) async {
      await openHome(tester);

      for (final unit in UnitId.values.skip(1)) {
        await tapFinder(tester, _lesson(unit));
        expect(routerOf(tester).state.uri.path, Routes.learn);
      }
    });

    testWidgets('screen readers hear whether a lesson is locked', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openHome(tester);

      expect(
        tester.getSemantics(_lesson(UnitId.bass)),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      expect(
        tester.getSemantics(_lesson(UnitId.treble)),
        isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
      );
      semantics.dispose();
    });

    for (final (route, required) in [
      (Routes.readingLesson('bass'), 'Treble clef'),
      (Routes.noteRound('bass'), 'Treble clef'),
      (Routes.noteRound('accidentals'), 'Bass clef'),
      (Routes.intervals, 'Accidentals'),
      (Routes.intervalRound, 'Accidentals'),
      (Routes.chords, 'Intervals'),
      (Routes.chordRound, 'Intervals'),
    ]) {
      testWidgets('$route stays locked however it is opened', (tester) async {
        final fakes = await openHome(tester);

        routerOf(tester).go(route);
        await tester.pumpAndSettle();

        expect(find.text('Lesson locked'), findsOneWidget);
        expect(
          find.text('Complete $required to unlock this lesson.'),
          findsOneWidget,
        );
        expect(find.byType(StaffView), findsNothing);
        expect(find.text('Start round'), findsNothing);
        await tapText(tester, 'Back to Learn');
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(fakes.progress.rounds, isEmpty);
      });
    }

    testWidgets('updates live when progress arrives', (tester) async {
      final fakes = await openHome(tester);

      fakes.profiles.emitUser(
        _user(
          totalXp: 90,
          streak: 1,
          lastPractice: '2026-11-28',
          dailyXp: 90,
          dailyDate: '2026-11-28',
          units: {UnitId.treble: 3},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('90 XP'), findsOneWidget);
      expect(find.text('1-day streak'), findsOneWidget);
      expect(find.text('Daily goal reached'), findsOneWidget);
      expect(_status(tester, UnitId.treble), LessonStatus.completed);
      expect(_status(tester, UnitId.bass), LessonStatus.current);
      await tapFinder(tester, _lesson(UnitId.bass));
      expect(find.byType(NoteReadingScreen), findsOneWidget);
    });

    testWidgets('a just finished round unlocks at once; a failed one not', (
      tester,
    ) async {
      final fakes = Fakes()..progress.user = _user(units: {UnitId.treble: 2});
      await openHome(tester, fakes: fakes);
      // The live stream hasn't caught up: only the saved round says so.
      final finishing = containerOf(tester)
          .read(lastRoundProvider.notifier)
          .finish(
            CompletedRound(
              unit: UnitId.treble,
              answers: List.filled(
                10,
                const SkillAnswer('read_treble_C4', correct: true),
              ),
            ),
            replayPath: Routes.noteRound('treble'),
          );
      await finishing;
      await tester.pump();
      expect(_status(tester, UnitId.bass), LessonStatus.current);

      fakes.progress.reject();
      await tester.pumpAndSettle();
      expect(_status(tester, UnitId.bass), LessonStatus.locked);
    });

    testWidgets('an open lesson is not taken away mid round', (tester) async {
      final fakes = Fakes()..profiles.user = _user(units: {UnitId.treble: 3});
      await openHome(tester, fakes: fakes);
      await tapFinder(tester, _lesson(UnitId.bass));
      await tester.tap(find.text('Start round'));
      await _pass(tester, const Duration(seconds: 1));

      fakes.profiles.emitUser(emptyUser);
      await _pass(tester, const Duration(seconds: 1));

      expect(find.byType(StaffView), findsOneWidget);
      await _pass(tester, const Duration(seconds: 61));
    });

    testWidgets('debug: every lesson can be unlocked and locked again', (
      tester,
    ) async {
      final fakes = await openHome(tester);

      await tapText(tester, 'Debug: unlock all lessons');
      expect(_statuses(tester), isNot(contains(LessonStatus.locked)));
      await tapFinder(tester, _lesson(UnitId.chords));
      expect(find.text('Start round'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tapText(tester, 'Debug: unlock all lessons');
      expect(_status(tester, UnitId.chords), LessonStatus.locked);
      expect(fakes.progress.rounds, isEmpty);
    });

    testWidgets('without a profile: first lesson only, no challenge', (
      tester,
    ) async {
      final fakes = Fakes()..profiles.user = null;
      await openHome(tester, fakes: fakes);

      expect(find.text('No progress yet'), findsOneWidget);
      expect(find.byType(DailyChallengeCard), findsNothing);
      expect(_status(tester, UnitId.treble), LessonStatus.current);
      expect(_status(tester, UnitId.bass), LessonStatus.locked);
      expect(find.textContaining('Passing rounds'), findsNothing);
    });

    testWidgets('a progress error can be retried', (tester) async {
      final fakes = Fakes()..profiles.watchFails = true;
      await openHome(tester, fakes: fakes);
      expect(find.text("Couldn't load your progress"), findsOneWidget);
      expect(find.byType(DailyChallengeCard), findsNothing);

      // A locked lesson says why it can't tell, and offers a retry.
      routerOf(tester).go(Routes.chords);
      await tester.pumpAndSettle();
      expect(find.textContaining('Your progress is needed'), findsOneWidget);

      fakes.profiles
        ..watchFails = false
        ..user = unlockedUser;
      await tapText(tester, 'Try again');
      expect(find.text('Start round'), findsOneWidget);
    });
  });

  group('days', () {
    testWidgets('an expired streak shows as 0', (tester) async {
      final fakes = Fakes()
        ..profiles.user = _user(streak: 9, lastPractice: '2026-11-26');
      await openHome(tester, fakes: fakes);

      expect(find.text('0-day streak'), findsOneWidget);
    });

    testWidgets('midnight resets the goal, the challenge and then the streak', (
      tester,
    ) async {
      final fakes = Fakes()
        ..now = DateTime(2026, 11, 28, 23, 59, 50)
        ..profiles.user = _user(
          streak: 4,
          lastPractice: '2026-11-28',
          dailyXp: 60,
          dailyDate: '2026-11-28',
          challengeDate: '2026-11-28',
        );
      await openHome(tester, fakes: fakes);
      expect(find.text('Today: 60 of 50 XP'), findsOneWidget);
      expect(find.text('Daily goal reached'), findsOneWidget);
      expect(find.textContaining('Completed today'), findsOneWidget);

      // The app stays open.
      fakes.now = DateTime(2026, 11, 29, 0, 0, 5);
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();

      expect(find.text('Today: 0 of 50 XP'), findsOneWidget);
      expect(find.text('Daily goal reached'), findsNothing);
      expect(find.text('Start challenge'), findsOneWidget);
      // Yesterday's practice still keeps the streak.
      expect(find.text('4-day streak'), findsOneWidget);
    });

    testWidgets('coming back days later refreshes the screen', (tester) async {
      final fakes = Fakes()
        ..profiles.user = _user(streak: 4, lastPractice: '2026-11-28');
      await openHome(tester, fakes: fakes);
      expect(find.text('4-day streak'), findsOneWidget);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      fakes.now = DateTime(2026, 11, 30, 8);
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      expect(find.text('0-day streak'), findsOneWidget);
    });
  });

  group('daily challenge', () {
    Future<void> startChallenge(WidgetTester tester) async {
      await tester.tap(find.text('Start challenge'));
      await _pass(tester, const Duration(seconds: 1));
    }

    testWidgets('shows its rules and the unlocked content', (tester) async {
      await openHome(tester);

      expect(
        find.text(
          '20 notes in 60 seconds. Answer them all with 80% or more '
          'for +40 XP.',
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(DailyChallengeCard),
          matching: find.text('Treble clef'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('20 notes end the round, reward it and update Home', (
      tester,
    ) async {
      final fakes = await openHome(tester);
      await startChallenge(tester);
      expect(find.textContaining('Note 1 of 20'), findsOneWidget);

      for (var i = 1; i <= 20; i++) {
        await _answerCorrectly(tester);
        expect(find.textContaining('Note $i of 20'), findsOneWidget);
        await _pass(tester, const Duration(milliseconds: 700));
      }
      await tester.pumpAndSettle();

      // Long before the 60 seconds are over.
      expect(find.byType(ResultsScreen), findsOneWidget);
      expect(fakes.progress.rounds.single.challengeDate, '2026-11-28');
      expect(find.text('+90 XP'), findsOneWidget);
      expect(find.text('Daily challenge completed!'), findsOneWidget);
      expect(
        find.text('Includes the 40 XP daily challenge reward'),
        findsOneWidget,
      );
      fakes.progress.accept();
      fakes.profiles.emitUser(_user(totalXp: 90, challengeDate: '2026-11-28'));
      await tester.pumpAndSettle();

      await tapText(tester, 'Back to Learn');
      expect(find.textContaining('Completed today'), findsOneWidget);
      expect(find.text('Start challenge'), findsNothing);
    });

    testWidgets('playing again after the reward earns no second one', (
      tester,
    ) async {
      final fakes = Fakes()..progress.user = _user(challengeDate: '2026-11-28');
      await openHome(tester, fakes: fakes);
      final finishing = containerOf(tester)
          .read(lastRoundProvider.notifier)
          .finish(
            CompletedRound.dailyChallenge(
              date: '2026-11-28',
              answers: List.filled(
                20,
                const SkillAnswer('read_treble_C4', correct: true),
              ),
            ),
            replayPath: Routes.dailyChallenge,
          );
      await finishing;
      routerOf(tester).go(Routes.results);
      await tester.pump(const Duration(seconds: 1));
      fakes.progress.accept();
      await tester.pumpAndSettle();

      expect(find.text('+50 XP'), findsOneWidget);
      expect(
        find.text("Today's challenge reward was already earned."),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Play again'));
      await tester.tap(find.text('Play again'));
      await _pass(tester, const Duration(seconds: 1));
      expect(find.byType(NoteRoundScreen), findsOneWidget);
      expect(find.textContaining('Note 1 of 20'), findsOneWidget);
      await _pass(tester, const Duration(seconds: 61));
    });

    testWidgets('running out of time earns no reward', (tester) async {
      final fakes = await openHome(tester);
      await startChallenge(tester);
      await _answerCorrectly(tester);
      await _pass(tester, const Duration(seconds: 61));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('+2 XP'), findsOneWidget);
      expect(
        find.text('To earn the reward, answer all 20 notes with 80% or more.'),
        findsOneWidget,
      );
      expect(fakes.progress.rounds.single.completesChallenge, isFalse);
      fakes.progress.accept();
      await tester.pumpAndSettle();
    });

    testWidgets('quitting saves nothing and returns to Home', (tester) async {
      final fakes = await openHome(tester);
      await startChallenge(tester);
      await _answerCorrectly(tester);
      await tester.tap(find.byType(CloseButton));
      await _pass(tester, const Duration(seconds: 1));
      await tester.tap(find.text('Quit'));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(PianoKeyboard), findsNothing);
      expect(fakes.progress.rounds, isEmpty);
    });

    testWidgets('a save that fails can be retried', (tester) async {
      final fakes = Fakes()..progress.failure = DataFailure.network;
      await openHome(tester, fakes: fakes);
      await startChallenge(tester);
      await _answerCorrectly(tester);
      await _pass(tester, const Duration(seconds: 61));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text("Couldn't save this round."), findsOneWidget);

      fakes.progress.failure = null;
      await tapText(tester, 'Try again');
      expect(fakes.progress.rounds, hasLength(1));
      fakes.progress.accept();
      await tester.pumpAndSettle();
    });
  });

  testWidgets('everything is translated to Spanish', (tester) async {
    await openHome(tester, language: 'es');

    for (final text in [
      'Ruta de lecciones',
      'Continúa aquí',
      'Reto diario',
      'Empezar reto',
      'Completa Clave de sol para desbloquearla',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });
}
