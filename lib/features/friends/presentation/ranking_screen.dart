import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/section_title.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/features/friends/presentation/friends_providers.dart';
import 'package:final_proyect/features/friends/presentation/widgets/add_friend_card.dart';
import 'package:final_proyect/features/friends/presentation/widgets/friend_code_card.dart';
import 'package:final_proyect/features/friends/presentation/widgets/ranking_card.dart';
import 'package:final_proyect/features/friends/presentation/widgets/request_card.dart';
import 'package:final_proyect/features/profile/presentation/profile_providers.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The Ranking tab: requests, this week's ranking, the user's friend code and
/// adding friends. All of it is live.
class RankingScreen extends ConsumerWidget {
  const RankingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final friends = ref.watch(friendListProvider);
    final own = ref.watch(publicProgressProvider);
    final ranking = ref.watch(rankingProvider);
    const gap = SizedBox(height: AppSpacing.md);
    const sectionGap = SizedBox(height: AppSpacing.xl);

    void retry() {
      ref
        ..invalidate(profileSyncProvider)
        ..invalidate(publicProgressProvider)
        ..invalidate(friendListProvider);
    }

    final List<Widget> content;
    if (friends.hasError || own.hasError) {
      content = [
        ErrorView(
          title: l10n.friendsErrorTitle,
          message: l10n.connectionRetryMessage,
          onRetry: retry,
        ),
      ];
    } else if (!friends.hasValue || !own.hasValue) {
      content = [const LoadingView()];
    } else if (own.value == null) {
      // For example, a first start without a connection.
      content = [
        EmptyView(
          title: l10n.progressMissingTitle,
          message: l10n.progressMissingMessage,
          icon: Icons.cloud_off_outlined,
          action: TextButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ),
      ];
    } else {
      final list = friends.requireValue;
      content = [
        if (list.incoming.isNotEmpty) ...[
          SectionTitle(l10n.requestsIncomingTitle),
          for (final friendship in list.incoming) ...[
            gap,
            RequestCard(
              key: ValueKey('request-${friendship.id}'),
              friendship: friendship,
              uid: list.uid,
              canAccept: list.canAccept,
            ),
          ],
          sectionGap,
        ],
        SectionTitle(l10n.rankingWeekTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.rankingWeekNote,
          style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        gap,
        RankingCard(entries: ranking!, list: list),
        if (list.isUnconfirmed) ...[
          gap,
          Text(l10n.friendsWaiting, textAlign: TextAlign.center),
          const LoadingView(),
        ] else if (list.friends.isEmpty)
          EmptyView(
            title: l10n.rankingNoFriendsTitle,
            message: l10n.rankingNoFriendsMessage,
            icon: Icons.group_add_outlined,
          ),
        sectionGap,
        FriendCodeCard(code: own.requireValue!.friendCode),
        sectionGap,
        SectionTitle(l10n.addFriendTitle),
        gap,
        const AddFriendCard(),
        if (list.outgoing.isNotEmpty) ...[
          sectionGap,
          SectionTitle(l10n.requestsOutgoingTitle),
          for (final friendship in list.outgoing) ...[
            gap,
            RequestCard(
              key: ValueKey('request-${friendship.id}'),
              friendship: friendship,
              uid: list.uid,
              canAccept: list.canAccept,
            ),
          ],
        ],
      ];
    }

    return Scaffold(
      body: ScreenBody(
        children: [
          Text(l10n.rankingTitle, style: textTheme.headlineSmall),
          sectionGap,
          ...content,
        ],
      ),
    );
  }
}
