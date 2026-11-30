import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:final_proyect/features/auth/domain/validators.dart';
import 'package:final_proyect/features/auth/presentation/auth_messages.dart';
import 'package:final_proyect/features/auth/presentation/widgets/auth_banner.dart';
import 'package:final_proyect/features/auth/presentation/widgets/password_field.dart';
import 'package:final_proyect/features/profile/presentation/delete_account_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Explains what deletion removes and asks for the password.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _password = TextEditingController();
  FieldError? _passwordError;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final error = AuthValidators.currentPassword(_password.text);
    setState(() => _passwordError = error);
    if (error != null) return;
    FocusScope.of(context).unfocus();
    // This screen is gone once the account is: Log in shows the message.
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.accountDeleted;
    final deleted = await ref
        .read(deleteAccountProvider.notifier)
        .delete(_password.text);
    if (deleted) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(deleteAccountProvider);
    const gap = SizedBox(height: AppSpacing.lg);

    final String? banner = switch (state.error) {
      null => null,
      NotConfirmed(failure: AuthFailure.invalidCredentials) =>
        l10n.deleteAccountWrongPassword,
      NotConfirmed(:final failure) => l10n.authFailureMessage(failure),
      Unfinished() => l10n.deleteAccountPartial,
    };

    return PopScope(
      // Leaving wouldn't stop it, so stay until it's done.
      canPop: !state.isDeleting,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.deleteAccount),
          automaticallyImplyLeading: !state.isDeleting,
        ),
        body: ScreenBody(
          children: [
            const Icon(
              Icons.warning_amber_outlined,
              size: AppSizes.largeIcon,
              color: AppColors.error,
            ),
            gap,
            Text(
              l10n.deleteAccountTitle,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            gap,
            Text(l10n.deleteAccountWarning),
            gap,
            Text(l10n.deleteAccountPassword),
            gap,
            PasswordField(
              label: l10n.passwordLabel,
              controller: _password,
              autofillHint: AutofillHints.password,
              errorText: l10n.fieldErrorMessage(_passwordError),
              enabled: !state.isDeleting,
              textInputAction: TextInputAction.done,
              onChanged: (_) {
                if (_passwordError != null) {
                  setState(() => _passwordError = null);
                }
              },
            ),
            gap,
            if (banner != null) ...[AuthBanner.error(banner), gap],
            if (state.isDeleting) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.deleteAccountProgress,
                  textAlign: TextAlign.center,
                ),
              ),
              gap,
            ],
            PrimaryButton(
              label: l10n.deleteAccountSubmit,
              isDestructive: true,
              isLoading: state.isDeleting,
              onPressed: _delete,
            ),
          ],
        ),
      ),
    );
  }
}
