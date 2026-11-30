import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/core/widgets/exercise/answer_option.dart';
import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_friends_repository.dart';
import '../helpers/fake_profile_repository.dart';
import '../helpers/fake_progress_repository.dart';
import '../helpers/fake_skill_stats_repository.dart';
import '../helpers/load_fonts.dart';
import '../helpers/pump_app.dart';

/// Flutter's own checks: 48 dp touch targets, a label on everything that can
/// be tapped, and text contrast. The piano isn't included: its black keys are
/// narrower than 48 dp, as on a real keyboard (docs/DESIGN.md).
Future<void> _check(
  WidgetTester tester,
  String screen, {
  bool contrast = true,
}) async {
  for (final guideline in [
    androidTapTargetGuideline,
    labeledTapTargetGuideline,
    if (contrast) textContrastGuideline,
  ]) {
    await expectLater(tester, meetsGuideline(guideline), reason: screen);
  }
}

void main() {
  setUpAll(loadAppFonts);
  setUp(useEmptyPreferences);

  for (final language in ['en', 'es']) {
    testWidgets('signed-out screens meet the guidelines: $language', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _usePhone(tester);
      useDeviceLocale(tester, language);
      await pumpApp(tester);

      for (final route in [
        Routes.login,
        Routes.register,
        Routes.resetPassword,
      ]) {
        routerOf(tester).go(route);
        await tester.pumpAndSettle();
        // On Registration the contrast check samples the wrong spot for a
        // field's helper text and reports two background colors. The helper's
        // real color is checked below.
        await _check(tester, route, contrast: route != Routes.register);
        if (route == Routes.register) {
          final helper = tester.widget<RichText>(
            find.descendant(
              of: find.textContaining(RegExp('At least 8|Al menos 8')),
              matching: find.byType(RichText),
            ),
          );
          // 8.0 on the background (docs/DESIGN.md).
          expect(helper.text.style?.color, AppColors.textSecondary);
        }
      }
      semantics.dispose();
    });

    testWidgets('signed-in screens meet the guidelines: $language', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _usePhone(tester);
      useDeviceLocale(tester, language);
      await pumpApp(
        tester,
        auth: FakeAuthRepository(user: testUser),
        profiles: FakeProfileRepository()
          ..user = unlockedUser
          ..publicProfile = emptyPublicProfile,
        friends: FakeFriendsRepository()
          ..add(friendshipWith('2', 'Beto'))
          ..add(
            friendshipWith(
              '3',
              'Carla',
              status: FriendshipStatus.pending,
              incoming: true,
            ),
          ),
        stats: FakeSkillStatsRepository()
          ..stats = const [
            SkillStat(skillId: 'chord_aug', attempts: 5, correct: 1),
          ],
      );

      for (final route in [
        Routes.learn,
        Routes.readingLesson('treble'),
        Routes.intervals,
        Routes.chords,
        Routes.results,
        Routes.ranking,
        Routes.profile,
        Routes.deleteAccount,
        '/missing',
      ]) {
        routerOf(tester).go(route);
        await tester.pumpAndSettle();
        await _check(tester, route);
      }

      routerOf(tester).go(Routes.melody);
      await tester.pumpAndSettle();
      await _check(tester, Routes.melody);

      // A piece has a piano, so only the labels are checked.
      routerOf(tester).go(Routes.melodyPiece('ode_to_joy'));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // An ear round, before and after answering.
      routerOf(tester).go(Routes.chordRound);
      await pumpFrames(tester);
      // One more frame: the lock check waits for the progress first.
      await tester.pump(const Duration(seconds: 1));
      await _check(tester, 'chord round');
      await tapFinder(tester, find.byType(AnswerOption).first);
      await _check(tester, 'chord feedback');
      semantics.dispose();
    });
  }
}

/// The size of the phone the app is tested on.
void _usePhone(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(384, 830);
  addTearDown(tester.view.reset);
}
