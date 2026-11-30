import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Home's way into melody practice. Always open.
class MelodyCard extends StatelessWidget {
  const MelodyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Card(
          child: InkWell(
            onTap: () => context.push(Routes.melody),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.primaryAction,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: AppSizes.minTouchTarget,
                      child: Icon(
                        Icons.library_music,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.melodyTitle, style: textTheme.titleSmall),
                        Text(
                          l10n.melodyCardSummary,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
