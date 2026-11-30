import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/app_logo.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/screen_title.dart';
import 'package:final_proyect/core/widgets/section_title.dart';
import 'package:final_proyect/features/home/presentation/daily_challenge_card.dart';
import 'package:final_proyect/features/home/presentation/lesson_card.dart';
import 'package:final_proyect/features/melody/presentation/melody_card.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/lesson_path_provider.dart';
import 'package:final_proyect/features/progress/presentation/now_provider.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:final_proyect/features/progress/presentation/progress_summary_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The screen that introduces each unit.
String _lessonRoute(UnitId unit) => switch (unit) {
  UnitId.treble => Routes.readingLesson(ReadingContent.treble.name),
  UnitId.bass => Routes.readingLesson(ReadingContent.bass.name),
  UnitId.accidentals => Routes.readingLesson(ReadingContent.accidentals.name),
  UnitId.intervals => Routes.intervals,
  UnitId.chords => Routes.chords,
};

/// The Learn tab: progress, the daily challenge and the lesson path, all live.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(userProgressProvider).value;
    final path = ref.watch(lessonPathProvider);
    const gap = SizedBox(height: AppSpacing.md);

    return Scaffold(
      body: ScreenBody(
        children: [
          Row(
            children: [
              const AppLogo(size: 40),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: ScreenTitle(l10n.appName)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          // Also shows loading, error and missing progress, with retry.
          const ProgressSummaryCard(),
          // Without a profile the challenge couldn't be saved or rewarded.
          if (path != null && user != null) ...[
            gap,
            DailyChallengeCard(
              user: user,
              path: path,
              now: ref.watch(nowProvider),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          // Needs no profile or progress, so it never waits.
          SectionTitle(l10n.freePracticeTitle),
          gap,
          const MelodyCard(),
          // The path waits for the progress, so no lesson flashes as locked.
          if (path != null) ...[
            const SizedBox(height: AppSpacing.xl),
            SectionTitle(l10n.pathTitle),
            for (final unit in UnitId.values) ...[
              gap,
              LessonCard(
                key: ValueKey('lesson-${unit.name}'),
                unit: unit,
                status: path.status(unit),
                rounds: user == null ? null : path.rounds(unit),
                onTap: () => context.push(_lessonRoute(unit)),
              ),
            ],
            if (kDebugMode) ...[
              gap,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.debugUnlockAll),
                value: ref.watch(debugUnlockAllProvider),
                onChanged: ref.read(debugUnlockAllProvider.notifier).set,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
