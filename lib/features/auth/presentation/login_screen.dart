import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/app_logo.dart';
import 'package:final_proyect/core/widgets/app_text_field.dart';
import 'package:final_proyect/core/widgets/language_switch.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/features/auth/domain/validators.dart';
import 'package:final_proyect/features/auth/presentation/auth_messages.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/auth/presentation/widgets/auth_banner.dart';
import 'package:final_proyect/features/auth/presentation/widgets/password_field.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  /// Errors appear after the first attempt, then update while typing.
  bool _showErrors = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  AuthFormController get _controller =>
      ref.read(authFormProvider(AuthForm.login).notifier);

  void _onChanged(String _) {
    _controller.clearFailure();
    if (_showErrors) setState(() {});
  }

  Future<void> _submit() async {
    setState(() => _showErrors = true);
    final valid =
        AuthValidators.email(_email.text) == null &&
        AuthValidators.currentPassword(_password.text) == null;
    if (!valid) return;
    FocusScope.of(context).unfocus();
    final signedIn = await _controller.signIn(
      email: _email.text.trim(),
      password: _password.text,
    );
    // Lets the phone's password manager offer to save the credentials.
    if (signedIn) TextInput.finishAutofillContext();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final form = ref.watch(authFormProvider(AuthForm.login));
    final busy = form.isSubmitting;

    String? error(FieldError? value) =>
        _showErrors ? l10n.fieldErrorMessage(value) : null;

    return Scaffold(
      body: ScreenBody(
        centered: true,
        children: [
          const Center(child: AppLogo()),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            header: true,
            // Shrinks instead of breaking the name in two with large text.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(l10n.appName, style: textTheme.displaySmall),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.loginSubtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxl),
          AutofillGroup(
            onDisposeAction: AutofillContextAction.cancel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.emailLabel,
                  hint: l10n.emailHint,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  errorText: error(AuthValidators.email(_email.text)),
                  onChanged: _onChanged,
                  enabled: !busy,
                ),
                const SizedBox(height: AppSpacing.lg),
                PasswordField(
                  label: l10n.passwordLabel,
                  controller: _password,
                  autofillHint: AutofillHints.password,
                  textInputAction: TextInputAction.done,
                  errorText: error(
                    AuthValidators.currentPassword(_password.text),
                  ),
                  onChanged: _onChanged,
                  onSubmitted: (_) => _submit(),
                  enabled: !busy,
                ),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: busy
                  ? null
                  : () => context.go(
                      Routes.resetPassword,
                      extra: _email.text.trim(),
                    ),
              child: Text(l10n.forgotPassword, textAlign: TextAlign.end),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (form.failure case final failure?) ...[
            AuthBanner.error(l10n.authFailureMessage(failure)),
            const SizedBox(height: AppSpacing.lg),
          ],
          PrimaryButton(
            label: l10n.loginTitle,
            onPressed: _submit,
            isLoading: busy,
          ),
          const SizedBox(height: AppSpacing.lg),
          TextButton(
            onPressed: busy ? null : () => context.go(Routes.register),
            child: Text(l10n.loginCreateAccount),
          ),
          const SizedBox(height: AppSpacing.xl),
          const LanguageSwitch(),
        ],
      ),
    );
  }
}
