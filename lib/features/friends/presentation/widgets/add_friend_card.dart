import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/app_text_field.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/features/auth/presentation/widgets/auth_banner.dart';
import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/friends/presentation/friend_messages.dart';
import 'package:final_proyect/features/friends/presentation/friends_providers.dart';
import 'package:final_proyect/features/profile/domain/friend_code.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Sends a request to the owner of a friend code.
class AddFriendCard extends ConsumerStatefulWidget {
  const AddFriendCard({super.key});

  @override
  ConsumerState<AddFriendCard> createState() => _AddFriendCardState();
}

class _AddFriendCardState extends ConsumerState<AddFriendCard> {
  final _code = TextEditingController();
  bool _sending = false;
  FriendError? _error;

  /// Who the last request went to.
  String? _sentTo;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _error = null;
      _sentTo = null;
    });
    final result = await ref
        .read(friendActionsProvider)
        .sendRequest(_code.text);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = result.error;
      _sentTo = result.recipient;
    });
    if (result.error == null) _code.clear();
  }

  /// Problems with what was typed show under the field.
  static bool _isAboutTheCode(FriendError error) => const {
    FriendError.invalidCode,
    FriendError.ownCode,
    FriendError.codeNotFound,
  }.contains(error);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error;
    final message = error == null ? null : l10n.friendErrorMessage(error);
    final underField = error != null && _isAboutTheCode(error);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: l10n.addFriendLabel,
              helperText: l10n.addFriendHelper(FriendCodeGenerator.length),
              errorText: underField ? message : null,
              controller: _code,
              enabled: !_sending,
              // Not a word: no suggestions or corrections.
              isSensitive: true,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              onChanged: (_) {
                if (_error != null || _sentTo != null) {
                  setState(() {
                    _error = null;
                    _sentTo = null;
                  });
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            if (message != null && !underField) ...[
              AuthBanner.error(message),
              const SizedBox(height: AppSpacing.md),
            ],
            if (_sentTo case final name?) ...[
              AuthBanner.success(l10n.requestSent(name)),
              const SizedBox(height: AppSpacing.md),
            ],
            PrimaryButton(
              label: l10n.addFriendSubmit,
              isLoading: _sending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
