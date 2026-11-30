import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/appear.dart';
import 'package:material_ui/material_ui.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: CircularProgressIndicator(semanticsLabel: context.l10n.loading),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String title;
  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => _MessageView(
    title: title,
    message: message,
    icon: icon,
    iconColor: AppColors.primary,
    action: action,
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
    this.action,
  });

  final String title;
  final String message;

  /// Shows a retry button when set.
  final VoidCallback? onRetry;

  /// Shown instead of the retry button when [onRetry] is null.
  final Widget? action;

  @override
  Widget build(BuildContext context) => _MessageView(
    title: title,
    message: message,
    icon: Icons.error_outline,
    iconColor: AppColors.error,
    announce: true,
    action: onRetry == null
        ? action
        : TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.retry),
          ),
  );
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.title,
    required this.message,
    required this.icon,
    required this.iconColor,
    this.action,
    this.announce = false,
  });

  final String title;
  final String message;
  final IconData icon;
  final Color iconColor;
  final Widget? action;

  /// Screen readers read the message when it appears.
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Appear(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppSizes.largeIcon, color: iconColor),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                container: true,
                liveRegion: announce,
                child: Column(
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      message,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
