import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:material_ui/material_ui.dart';

/// Result of a form submission. Pairs color with an icon and text, and is
/// announced by screen readers when it appears.
class AuthBanner extends StatelessWidget {
  const AuthBanner.error(this.message, {super.key})
    : color = AppColors.error,
      icon = Icons.error_outline;

  const AuthBanner.success(this.message, {super.key})
    : color = AppColors.success,
      icon = Icons.check_circle_outline;

  final String message;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      ),
    );
  }
}
