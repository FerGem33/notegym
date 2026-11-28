import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/app_text_field.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/features/auth/domain/auth_repository.dart';
import 'package:final_proyect/features/auth/domain/validators.dart';
import 'package:final_proyect/features/auth/presentation/auth_messages.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/auth/presentation/widgets/auth_banner.dart';
import 'package:final_proyect/features/auth/presentation/widgets/password_field.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  bool _showErrors = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  AuthFormController get _controller =>
      ref.read(authFormProvider(AuthForm.register).notifier);

  void _onChanged(String _) {
    _controller.clearFailure();
    if (_showErrors) setState(() {});
  }

  Future<void> _submit() async {
    setState(() => _showErrors = true);
    final errors = [
      AuthValidators.displayName(_name.text),
      AuthValidators.email(_email.text),
      AuthValidators.newPassword(_password.text),
      AuthValidators.confirmation(_confirmation.text, _password.text),
    ];
    if (errors.any((error) => error != null)) return;
    FocusScope.of(context).unfocus();

    // Read now: a successful registration leaves this screen.
    final messenger = ScaffoldMessenger.of(context);
    final nameNotSavedMessage = context.l10n.registerNameNotSaved;

    final result = await _controller.register(
      displayName: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
    );
    if (result == null) return;
    TextInput.finishAutofillContext();
    if (result == RegistrationResult.nameNotSaved) {
      messenger.showSnackBar(SnackBar(content: Text(nameNotSavedMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final form = ref.watch(authFormProvider(AuthForm.register));
    final busy = form.isSubmitting;
    const gap = SizedBox(height: AppSpacing.lg);

    String? error(FieldError? value) =>
        _showErrors ? l10n.fieldErrorMessage(value) : null;

    return PopScope(
      // Leaving mid-request would hide its result.
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.registerTitle)),
        body: ScreenBody(
          children: [
            AutofillGroup(
              onDisposeAction: AutofillContextAction.cancel,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: l10n.nameLabel,
                    helperText: l10n.nameHelper(
                      AuthValidators.nameMinLength,
                      AuthValidators.nameMaxLength,
                    ),
                    controller: _name,
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.nickname],
                    errorText: error(AuthValidators.displayName(_name.text)),
                    onChanged: _onChanged,
                    enabled: !busy,
                  ),
                  gap,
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
                  gap,
                  PasswordField(
                    label: l10n.passwordLabel,
                    helperText: l10n.passwordHelper(
                      AuthValidators.passwordMinLength,
                    ),
                    controller: _password,
                    autofillHint: AutofillHints.newPassword,
                    textInputAction: TextInputAction.next,
                    errorText: error(
                      AuthValidators.newPassword(_password.text),
                    ),
                    onChanged: _onChanged,
                    enabled: !busy,
                  ),
                  gap,
                  PasswordField(
                    label: l10n.confirmPasswordLabel,
                    controller: _confirmation,
                    autofillHint: AutofillHints.newPassword,
                    textInputAction: TextInputAction.done,
                    errorText: error(
                      AuthValidators.confirmation(
                        _confirmation.text,
                        _password.text,
                      ),
                    ),
                    onChanged: _onChanged,
                    onSubmitted: (_) => _submit(),
                    enabled: !busy,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (form.failure case final failure?) ...[
              AuthBanner.error(l10n.authFailureMessage(failure)),
              gap,
            ],
            PrimaryButton(
              label: l10n.registerSubmit,
              onPressed: _submit,
              isLoading: busy,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: busy ? null : () => context.go(Routes.login),
              child: Text(l10n.backToLogin),
            ),
          ],
        ),
      ),
    );
  }
}
