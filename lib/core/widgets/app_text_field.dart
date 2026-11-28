import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:material_ui/material_ui.dart';

/// Text field with a visible label above it and an optional error message.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.suffixIcon,
    this.obscureText = false,
    this.isSensitive = false,
    this.enabled = true,
  });

  final String label;
  final String? hint;

  /// Guidance shown under the field while there is no error.
  final String? helperText;
  final String? errorText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final Widget? suffixIcon;
  final bool obscureText;

  /// Keeps the keyboard from suggesting, correcting or learning the value,
  /// even while it is visible. Always on for obscured text and emails.
  final bool isSensitive;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final plainInput =
        !obscureText &&
        !isSensitive &&
        keyboardType != TextInputType.emailAddress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Screen readers get the label from the field itself.
        ExcludeSemantics(
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            autofillHints: enabled ? autofillHints : null,
            obscureText: obscureText,
            enableSuggestions: plainInput,
            autocorrect: plainInput,
            enableIMEPersonalizedLearning: !isSensitive && !obscureText,
            enabled: enabled,
            decoration: InputDecoration(
              hintText: hint,
              helperText: helperText,
              helperMaxLines: 3,
              errorText: errorText,
              suffixIcon: suffixIcon,
            ),
          ),
        ),
      ],
    );
  }
}
