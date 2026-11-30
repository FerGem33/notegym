import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/friends/domain/ranking.dart';
import 'package:final_proyect/features/friends/presentation/friend_messages.dart';
import 'package:final_proyect/features/friends/presentation/friends_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The weekly ranking. Friends are removed from their row.
class RankingCard extends StatelessWidget {
  const RankingCard({super.key, required this.entries, required this.list});

  final List<RankingEntry> entries;
  final FriendList list;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (index, entry) in entries.indexed) ...[
          if (index > 0) const Divider(height: 1),
          _RankingRow(
            key: ValueKey('ranking-${entry.uid}'),
            entry: entry,
            friendship: entry.isMe ? null : list.withUser(entry.uid),
          ),
        ],
      ],
    ),
  );
}

class _RankingRow extends ConsumerStatefulWidget {
  const _RankingRow({super.key, required this.entry, this.friendship});

  final RankingEntry entry;

  /// Null for the user's own row.
  final Friendship? friendship;

  @override
  ConsumerState<_RankingRow> createState() => _RankingRowState();
}

class _RankingRowState extends ConsumerState<_RankingRow> {
  bool _removing = false;

  Future<void> _remove() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(friendActionsProvider);
    final friendship = widget.friendship!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.friendRemoveTitle(widget.entry.name)),
        content: Text(l10n.friendRemoveMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.friendRemoveConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _removing = true);
    final error = await actions.delete(friendship);
    if (mounted) setState(() => _removing = false);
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
    final entry = widget.entry;
    final unavailable = entry.weeklyXp == null && !entry.isLoading;

    final String xp;
    if (entry.weeklyXp case final value?) {
      xp = l10n.rankingXp(value);
    } else {
      xp = entry.isLoading
          ? l10n.rankingRowLoading
          : l10n.rankingRowUnavailable;
    }

    return ColoredBox(
      // The "(you)" label also marks the row, not only the color.
      color: entry.isMe
          ? AppColors.accent.withValues(alpha: 0.12)
          : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.xs,
          top: AppSpacing.md,
          bottom: AppSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: MergeSemantics(
                child: Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: AppSpacing.xxl,
                      ),
                      child: Text(
                        entry.rank?.toString() ?? '–',
                        semanticsLabel: entry.rank == null
                            ? null
                            : l10n.rankingPosition(entry.rank!),
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Stacked, so long names and large text still fit.
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.isMe
                                ? l10n.rankingYou(entry.name)
                                : entry.name,
                            style: textTheme.titleSmall,
                          ),
                          Text(xp, style: textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (unavailable && !entry.isMe)
              IconButton(
                onPressed: () =>
                    ref.invalidate(friendProfileProvider(entry.uid)),
                tooltip: l10n.retry,
                icon: const Icon(Icons.refresh),
              ),
            if (widget.friendship != null)
              _removing
                  ? SizedBox.square(
                      dimension: AppSizes.minTouchTarget,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          semanticsLabel: l10n.loading,
                        ),
                      ),
                    )
                  : IconButton(
                      onPressed: _remove,
                      tooltip: l10n.friendRemove(entry.name),
                      icon: const Icon(
                        Icons.person_remove_outlined,
                        color: AppColors.textSecondary,
                      ),
                    )
            else
              const SizedBox(width: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
