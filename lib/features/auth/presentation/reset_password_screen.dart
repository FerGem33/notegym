import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/app_text_field.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/features/auth/domain/validators.dart';
import 'package:final_proyect/features/auth/presentation/auth_messages.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/auth/presentation/widgets/auth_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  late final _email = TextEditingController(text: widget.initialEmail);

  bool _showErrors = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  AuthFormController get _controller =>
      ref.read(authFormProvider(AuthForm.resetPassword).notifier);

  void _onChanged(String _) {
    _controller.clearFailure();
    // The confirmation referred to the previous address.
    setState(() => _sent = false);
  }

  Future<void> _submit() async {
    setState(() {
      _showErrors = true;
      _sent = false;
    });
    if (AuthValidators.email(_email.text) != null) return;
    FocusScope.of(context).unfocus();
    final sent = await _controller.sendPasswordReset(
      email: _email.text.trim(),
      languageCode: Localizations.localeOf(context).languageCode,
    );
    if (sent && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final form = ref.watch(authFormProvider(AuthForm.resetPassword));
    final busy = form.isSubmitting;
    const gap = SizedBox(height: AppSpacing.lg);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.resetTitle)),
      body: ScreenBody(
        children: [
          Text(l10n.resetInstructions),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            label: l10n.emailLabel,
            hint: l10n.emailHint,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.send,
            autofillHints: const [AutofillHints.email],
            errorText: _showErrors
                ? l10n.fieldErrorMessage(AuthValidators.email(_email.text))
                : null,
            onChanged: _onChanged,
            onSubmitted: (_) => _submit(),
            enabled: !busy,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (form.failure case final failure?) ...[
            AuthBanner.error(l10n.authFailureMessage(failure)),
            gap,
          ],
          // Same message whether or not the account exists.
          if (_sent) ...[AuthBanner.success(l10n.resetSent), gap],
          PrimaryButton(
            label: l10n.resetSubmit,
            onPressed: _submit,
            isLoading: busy,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.go(Routes.login),
            child: Text(l10n.backToLogin),
          ),
        ],
      ),
    );
  }
}
