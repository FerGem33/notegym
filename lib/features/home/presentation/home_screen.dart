import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder Learn tab. Phase 9 replaces it with the lesson path.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: ScreenBody(
        children: [
          Text(l10n.appName, style: textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.learnSubtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _ModeCard(
            title: l10n.noteReadingTitle,
            summary: l10n.noteReadingSummary,
            icon: Icons.music_note,
            route: Routes.noteReading,
          ),
          const SizedBox(height: AppSpacing.md),
          _ModeCard(
            title: l10n.intervalsTitle,
            summary: l10n.intervalsSummary,
            icon: Icons.hearing,
            route: Routes.intervals,
          ),
          const SizedBox(height: AppSpacing.md),
          _ModeCard(
            title: l10n.chordsTitle,
            summary: l10n.chordsSummary,
            icon: Icons.piano,
            route: Routes.chords,
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.summary,
    required this.icon,
    required this.route,
  });

  final String title;
  final String summary;
  final IconData icon;
  final String route;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Card(
        child: InkWell(
          onTap: () => context.push(route),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primaryAction,
                    borderRadius: BorderRadius.circular(AppSpacing.md),
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.minTouchTarget,
                    child: Icon(icon, color: AppColors.textPrimary),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.titleSmall),
                      Text(summary, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
