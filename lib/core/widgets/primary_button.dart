import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Full-width main action with loading and disabled states.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isDestructive = false,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;

  /// Shows a spinner and blocks taps.
  final bool isLoading;

  /// For actions that delete data.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: isDestructive
            ? FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.background,
              )
            : null,
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.accent,
                  semanticsLabel: '$label, ${context.l10n.loading}',
                ),
              )
            : Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
