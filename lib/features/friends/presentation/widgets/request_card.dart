import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/friends/presentation/friend_messages.dart';
import 'package:final_proyect/features/friends/presentation/friends_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A pending request: the recipient can accept or decline it, and the sender
/// can cancel it.
class RequestCard extends ConsumerStatefulWidget {
  const RequestCard({
    super.key,
    required this.friendship,
    required this.uid,
    required this.canAccept,
  });

  final Friendship friendship;

  /// The signed-in user.
  final String uid;

  /// False once the user has the most friends allowed.
  final bool canAccept;

  @override
  ConsumerState<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends ConsumerState<RequestCard> {
  bool _busy = false;

  Future<void> _run(Future<FriendError?> Function() action) async {
    if (_busy) return;
    // The card may be gone when the answer arrives.
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _busy = true);
    final error = await action();
    if (mounted) setState(() => _busy = false);
    if (error != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.friendErrorMessage(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final actions = ref.read(friendActionsProvider);
    final incoming = widget.friendship.requestedBy != widget.uid;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.friendship.otherName(widget.uid),
              style: textTheme.titleSmall,
            ),
            if (!incoming)
              Text(
                l10n.requestPending,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            if (incoming && !widget.canAccept)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  l10n.friendErrorFull(maxFriendships),
                  style: textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            if (_busy)
              LinearProgressIndicator(semanticsLabel: l10n.loading)
            else
              Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  TextButton(
                    onPressed: () =>
                        _run(() => actions.delete(widget.friendship)),
                    child: Text(
                      incoming ? l10n.requestDecline : l10n.requestCancel,
                    ),
                  ),
                  if (incoming)
                    FilledButton(
                      onPressed: widget.canAccept
                          ? () => _run(() => actions.accept(widget.friendship))
                          : null,
                      child: Text(l10n.requestAccept),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
