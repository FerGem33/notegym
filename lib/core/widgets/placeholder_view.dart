import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';

/// Temporary content for screens built in a later phase.
class PlaceholderView extends StatelessWidget {
  const PlaceholderView({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        EmptyView(title: title, message: message, icon: icon),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.accent),
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Text(
              context.l10n.placeholderBadge,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: AppColors.accent),
            ),
          ),
        ),
      ],
    );
  }
}
