import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/core/widgets/exercise/answer_option.dart';
import 'package:final_proyect/core/widgets/piano/piano_keyboard.dart';
import 'package:final_proyect/core/widgets/staff/staff_view.dart';
import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_friends_repository.dart';
import '../helpers/fake_profile_repository.dart';
import '../helpers/fake_progress_repository.dart';
import '../helpers/fake_skill_stats_repository.dart';
import '../helpers/pump_app.dart';

/// The longest name allowed.
const _longName = 'Maximiliana Wolfeschlege';

/// Friends and requests with long names, and one friend who can't be read.
FakeFriendsRepository _friends() => FakeFriendsRepository()
  ..add(friendshipWith('2', _longName))
  ..add(friendshipWith('3', 'WWWWWWWWWWWWWWWWWWWWWWWW'))
  ..add(
    friendshipWith(
      '4',
      _longName,
      status: FriendshipStatus.pending,
      incoming: true,
    ),
  )
  ..add(friendshipWith('5', _longName, status: FriendshipStatus.pending));

const _weakStats = [
  SkillStat(skillId: 'read_treble_Cs4', attempts: 9999, correct: 1),
  SkillStat(
    skillId: 'interval_m7',
    attempts: 120,
    correct: 3,
    confusions: {'M7': 90},
  ),
  SkillStat(
    skillId: 'chord_aug',
    attempts: 12,
    correct: 3,
    confusions: {'dim': 9},
  ),
];

const _signedOutRoutes = [Routes.login, Routes.register, Routes.resetPassword];

const _signedInRoutes = [
  Routes.learn,
  '${Routes.noteReading}/treble',
  '${Routes.noteReading}/bass',
  '${Routes.noteReading}/accidentals',
  '${Routes.noteReading}/unknown',
  Routes.intervals,
  Routes.chords,
  Routes.results,
  Routes.ranking,
  Routes.profile,
  Routes.deleteAccount,
  Routes.componentGallery,
  Routes.musicDemo,
  '/missing',
];

/// Submits an empty form so every validation message is on screen.
Future<void> _showFormErrors(WidgetTester tester) async {
  final button = find.byType(FilledButton);
  await tester.ensureVisible(button);
  await pumpFrames(tester);
  await tester.tap(button);
  await pumpFrames(tester);
}

/// Loads the bundled font so text is measured as on the phone.
Future<void> _loadFont() async {
  final music = FontLoader('Bravura')
    ..addFont(rootBundle.load('assets/fonts/Bravura.otf'));
  await music.load();
  final loader = FontLoader('Inter');
  for (final weight in ['Regular', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadFont);
  setUp(useEmptyPreferences);

  const sizes = {'narrow': Size(320, 640), 'landscape': Size(740, 360)};

  for (final language in ['en', 'es']) {
    for (final MapEntry(key: name, value: size) in sizes.entries) {
      testWidgets('no overflow: $language, $name, 2x text', (tester) async {
        useDeviceLocale(tester, language);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final auth = FakeAuthRepository();
        final progress = FakeProgressRepository();
        // Real-looking values for the progress card.
        final profiles = FakeProfileRepository()
          // The intervals unit done: all twelve answers are offered.
          ..user = const UserProfile(
            displayName: 'Ana',
            language: 'en',
            totalXp: 123456,
            streakCount: 365,
            lastPracticeDate: '2026-11-28',
            dailyDate: '2026-11-28',
            dailyXp: 250,
            unitProgress: {
              UnitId.treble: 3,
              UnitId.bass: 3,
              UnitId.accidentals: 3,
              UnitId.intervals: 3,
              UnitId.chords: 3,
            },
          )
          ..publicProfile = emptyPublicProfile;
        await pumpApp(
          tester,
          auth: auth,
          profiles: profiles..denied.add('3'),
          progress: progress,
          friends: _friends(),
          stats: FakeSkillStatsRepository()..stats = _weakStats,
        );

        Future<void> visit(String route) async {
          routerOf(tester).go(route);
          // Not pumpAndSettle: the gallery spinner never stops.
          await pumpFrames(tester);
          expect(tester.takeException(), isNull, reason: route);
        }

        for (final route in _signedOutRoutes) {
          await visit(route);
          await _showFormErrors(tester);
          expect(tester.takeException(), isNull, reason: '$route errors');
        }

        // The longest error banner.
        auth.failure = AuthFailure.emailInUse;
        await visit(Routes.resetPassword);
        await tester.enterText(find.byType(TextField), 'ana@example.com');
        await _showFormErrors(tester);
        expect(tester.takeException(), isNull, reason: 'error banner');

        auth.emit(testUser);
        await pumpFrames(tester);
        for (final route in _signedInRoutes) {
          await visit(route);
        }

        // The whole of the two long tabs.
        for (final route in [Routes.ranking, Routes.profile]) {
          await visit(route);
          for (var i = 0; i < 12; i++) {
            await tester.drag(
              find.byType(SingleChildScrollView).hitTestable().first,
              const Offset(0, -300),
            );
            await pumpFrames(tester);
            expect(tester.takeException(), isNull, reason: '$route $i');
          }
        }

        // Removing a friend, and a deletion with a wrong password.
        await visit(Routes.ranking);
        final remove = find.byIcon(Icons.person_remove_outlined).first;
        await tester.ensureVisible(remove);
        await pumpFrames(tester);
        await tester.tap(remove);
        await pumpFrames(tester);
        expect(tester.takeException(), isNull, reason: 'remove dialog');
        await tester.tap(find.byType(TextButton).last);
        await pumpFrames(tester);
        await visit(Routes.deleteAccount);
        await tester.enterText(find.byType(TextField), 'wrong');
        await _showFormErrors(tester);
        expect(tester.takeException(), isNull, reason: 'deletion error');

        // A running round with feedback on screen, then paused.
        await visit(Routes.noteRound('accidentals'));
        // One more frame: the lock check waits for the progress first.
        await tester.pump();
        expect(find.byType(StaffView), findsOneWidget);
        await tester.tapAt(
          tester.getRect(find.byType(PianoKeyboard)).bottomLeft +
              const Offset(8, -8),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull, reason: 'feedback');

        await tester.tap(find.byType(CloseButton));
        await pumpFrames(tester);
        expect(tester.takeException(), isNull, reason: 'quit dialog');
        await tester.tap(find.byType(TextButton).first);
        await pumpFrames(tester);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await pumpFrames(tester);
        expect(tester.takeException(), isNull, reason: 'paused');
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );

        // The daily challenge, running with feedback.
        await visit(Routes.dailyChallenge);
        await tester.pump();
        expect(find.byType(StaffView), findsOneWidget);
        await tester.tapAt(
          tester.getRect(find.byType(PianoKeyboard)).bottomLeft +
              const Offset(8, -8),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull, reason: 'challenge feedback');
        await tester.tap(find.byType(CloseButton));
        await pumpFrames(tester);
        await tester.tap(find.byType(TextButton).last);
        await pumpFrames(tester);

        // Interval training with all twelve answers, answered, and quitting.
        await visit(Routes.intervals);
        await visit(Routes.intervalRound);
        expect(find.byType(AnswerOption), findsNWidgets(12));
        final choice = find.byType(AnswerOption).first;
        await tester.ensureVisible(choice);
        await pumpFrames(tester);
        await tester.tap(choice);
        await pumpFrames(tester);
        expect(tester.takeException(), isNull, reason: 'interval feedback');
        await tester.tap(find.byType(CloseButton));
        await pumpFrames(tester);
        expect(tester.takeException(), isNull, reason: 'interval quit');
        await tester.tap(find.byType(TextButton).last);
        await pumpFrames(tester);

        // Chord training, answered, and quitting.
        await visit(Routes.chords);
        await visit(Routes.chordRound);
        expect(find.byType(AnswerOption), findsNWidgets(4));
        final chord = find.byType(AnswerOption).first;
        await tester.ensureVisible(chord);
        await pumpFrames(tester);
        await tester.tap(chord);
        await pumpFrames(tester);
        expect(tester.takeException(), isNull, reason: 'chord feedback');
        await tester.tap(find.byType(CloseButton));
        await pumpFrames(tester);
        expect(tester.takeException(), isNull, reason: 'chord quit');
        await tester.tap(find.byType(TextButton).last);
        await pumpFrames(tester);

        // Results with the longest save message and a retry button.
        final results = containerOf(tester).read(lastRoundProvider.notifier);
        progress.failure = DataFailure.network;
        await results.finish(
          CompletedRound(
            unit: UnitId.accidentals,
            answers: [
              for (var i = 0; i < 120; i++)
                const SkillAnswer('read_treble_Cs4', correct: true),
            ],
          ),
          replayPath: Routes.noteRound('accidentals'),
        );
        await visit(Routes.results);

        // The longest results: a completed daily challenge.
        progress.failure = null;
        await results.finish(
          CompletedRound.dailyChallenge(
            date: '2026-11-28',
            answers: [
              for (var i = 0; i < 20; i++)
                const SkillAnswer('read_treble_C4', correct: true),
            ],
          ),
          replayPath: Routes.dailyChallenge,
        );
        await pumpFrames(tester);
        expect(tester.takeException(), isNull, reason: 'challenge results');
        // Stops the timer that waits for the server.
        progress.accept();
        await pumpFrames(tester);

        // A Home with locked lessons and the challenge still to do.
        profiles.user = emptyUser;
        containerOf(tester).invalidate(userProgressProvider);
        await visit(Routes.learn);
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -3000),
        );
        await pumpFrames(tester);
        expect(tester.takeException(), isNull, reason: 'new account Home');
        await visit(Routes.chords);
        expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      });
    }
  }
}
