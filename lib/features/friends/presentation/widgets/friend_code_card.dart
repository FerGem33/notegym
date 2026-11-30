import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The user's own code, to share with friends.
class FriendCodeCard extends StatelessWidget {
  const FriendCodeCard({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Text(l10n.friendCodeTitle, style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            // Shrinks instead of wrapping: a split code is easy to misread.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                code,
                // Read one character at a time.
                semanticsLabel: l10n.friendCodeSpoken(code.split('').join(' ')),
                style: textTheme.headlineSmall?.copyWith(
                  color: AppColors.accent,
                  letterSpacing: 3,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.friendCodeHint,
              style: textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            TextButton.icon(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await Clipboard.setData(ClipboardData(text: code));
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.friendCodeCopied)),
                );
              },
              icon: const Icon(Icons.copy),
              label: Text(l10n.friendCodeCopy),
            ),
          ],
        ),
      ),
    );
  }
}
