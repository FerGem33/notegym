import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/widgets/app_logo.dart';
import 'package:final_proyect/core/widgets/exercise/answer_banner.dart';
import 'package:final_proyect/core/widgets/exercise/answer_option.dart';
import 'package:final_proyect/core/widgets/language_switch.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/features/home/presentation/lesson_card.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/lesson_path.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_profile_repository.dart';
import '../helpers/fake_progress_repository.dart';
import '../helpers/load_fonts.dart';
import '../helpers/localized_host.dart';
import '../helpers/pump_app.dart';

/// Records the vibrations asked of the phone.
List<String> _recordHaptics(WidgetTester tester) {
  final haptics = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        haptics.add('${call.arguments}'.split('.').last);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return haptics;
}

/// A narrow phone with the system text at twice its size.
void _useNarrowLargeText(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 640);
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// Whether the text found is laid out on a single line.
bool _isOneLine(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: text, matching: find.byType(RichText)),
  );
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: 0,
      extentOffset: paragraph.text.toPlainText().length,
    ),
  );
  return boxes.map((box) => box.top.round()).toSet().length == 1;
}

Future<void> _finishRound(WidgetTester tester, {required bool correct}) async {
  await containerOf(tester)
      .read(lastRoundProvider.notifier)
      .finish(
        CompletedRound(
          unit: UnitId.treble,
          answers: [
            for (var i = 0; i < 60; i++)
              SkillAnswer('read_treble_C4', correct: correct),
          ],
        ),
        replayPath: Routes.noteRound('treble'),
      );
  routerOf(tester).go(Routes.results);
  await pumpFrames(tester);
}

Future<void> _pumpSignedIn(WidgetTester tester) => pumpApp(
  tester,
  auth: FakeAuthRepository(user: testUser),
  profiles: FakeProfileRepository()
    ..user = emptyUser
    ..publicProfile = emptyPublicProfile,
);

void main() {
  setUpAll(loadAppFonts);
  setUp(useEmptyPreferences);

  group('large text on a narrow phone keeps words whole', () {
    for (final language in ['en', 'es']) {
      testWidgets('Log in and the language switch: $language', (tester) async {
        useDeviceLocale(tester, language);
        _useNarrowLargeText(tester);
        await pumpApp(tester);

        expect(_isOneLine(tester, find.text('NoteGym')), isTrue);
        for (final name in ['English', 'Español']) {
          expect(_isOneLine(tester, find.text(name)), isTrue, reason: name);
        }
        expect(
          tester.getSize(find.byType(SegmentedButton<String>)).height,
          greaterThanOrEqualTo(48),
        );
        expect(
          tester.getSize(find.byType(LanguageSwitch)).width,
          lessThanOrEqualTo(320),
        );
      });
    }

    testWidgets('the Home title and the XP earned', (tester) async {
      useDeviceLocale(tester, 'es');
      _useNarrowLargeText(tester);
      await _pumpSignedIn(tester);
      expect(_isOneLine(tester, find.text('NoteGym')), isTrue);

      await _finishRound(tester, correct: true);
      expect(_isOneLine(tester, find.text('+130 XP')), isTrue);
    });
  });

  group('names and marks', () {
    testWidgets('the splash screen shows the logo and the name', (
      tester,
    ) async {
      useDeviceLocale(tester, 'es');
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: false),
        settle: false,
      );
      await pumpFrames(tester);

      expect(find.byType(AppLogo), findsOneWidget);
      expect(find.text('NoteGym'), findsOneWidget);
      expect(find.bySemanticsLabel('Cargando'), findsOneWidget);
    });

    testWidgets('screen titles are headings for screen readers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      useDeviceLocale(tester, 'en');
      await _pumpSignedIn(tester);

      for (final (route, title) in [
        (Routes.learn, 'NoteGym'),
        (Routes.ranking, 'Friends and ranking'),
        (Routes.profile, 'Profile and stats'),
      ]) {
        routerOf(tester).go(route);
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.text(title)),
          isSemantics(isHeader: true),
          reason: route,
        );
      }
      semantics.dispose();
    });

    testWidgets('errors are announced; empty states are not', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        localizedHost(const ErrorView(title: 'Broken', message: 'Sorry')),
      );
      expect(
        tester.getSemantics(find.text('Broken')),
        isSemantics(isLiveRegion: true),
      );

      await tester.pumpWidget(
        localizedHost(const EmptyView(title: 'None', message: 'Nothing')),
      );
      expect(
        tester.getSemantics(find.text('None')),
        isSemantics(isLiveRegion: false),
      );
      semantics.dispose();
    });
  });

  group('haptics', () {
    testWidgets('a passed round vibrates once, a failed one not at all', (
      tester,
    ) async {
      useDeviceLocale(tester, 'en');
      final haptics = _recordHaptics(tester);
      await _pumpSignedIn(tester);

      await _finishRound(tester, correct: false);
      expect(haptics, isEmpty);

      routerOf(tester).go(Routes.learn);
      await tester.pumpAndSettle();
      await _finishRound(tester, correct: true);
      // A rebuild doesn't repeat it.
      await tester.pump(const Duration(seconds: 4));
      expect(haptics, ['mediumImpact']);
    });
  });

  group('motion', () {
    Widget option(AnswerMark mark) => localizedHost(
      Center(
        child: SizedBox(
          width: 160,
          child: AnswerOption(label: 'Minor', mark: mark, onPressed: null),
        ),
      ),
    );

    testWidgets('a wrong choice shakes and comes to rest', (tester) async {
      await tester.pumpWidget(option(AnswerMark.none));
      final rest = tester.getCenter(find.text('Minor'));

      await tester.pumpWidget(option(AnswerMark.wrong));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getCenter(find.text('Minor')).dx, isNot(rest.dx));

      await tester.pumpAndSettle();
      // The icon moves the label, so compare with the option's own center.
      expect(
        tester.getCenter(find.byType(Material).last).dx,
        moreOrLessEquals(rest.dx, epsilon: 0.1),
      );
    });

    testWidgets('reduced motion: nothing shakes or fades in', (tester) async {
      _reduceMotion(tester);
      await tester.pumpWidget(option(AnswerMark.none));
      final shape = find.byType(Material).last;
      final rest = tester.getRect(shape);
      await tester.pumpWidget(option(AnswerMark.wrong));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getRect(shape), rest);

      await tester.pumpWidget(
        localizedHost(const AnswerBanner(correct: true, message: 'Yes')),
      );
      // Let the zero-length animation take its one frame.
      await tester.pump();
      final opacity = tester.widget<Opacity>(
        find.ancestor(of: find.text('Yes'), matching: find.byType(Opacity)),
      );
      expect(opacity.opacity, 1);
    });

    testWidgets('an unlock is held until Home can be seen', (tester) async {
      Widget card(LessonStatus status, {required bool visible}) =>
          localizedHost(
            TickerMode(
              enabled: visible,
              child: LessonCard(
                unit: UnitId.bass,
                status: status,
                rounds: 0,
                onTap: () {},
              ),
            ),
          );
      await tester.pumpWidget(card(LessonStatus.locked, visible: true));
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);

      // Unlocked while another screen covers Home.
      await tester.pumpWidget(card(LessonStatus.current, visible: false));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsNothing);

      await tester.pumpWidget(card(LessonStatus.current, visible: true));
      await tester.pump(const Duration(milliseconds: 100));
      // Both are on screen while one replaces the other.
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.lock_outline), findsNothing);
    });
  });
}
