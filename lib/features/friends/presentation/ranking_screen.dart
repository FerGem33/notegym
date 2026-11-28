import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/placeholder_view.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder. Phase 10 adds friends and the live ranking.
class RankingScreen extends StatelessWidget {
  const RankingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: ScreenBody(
        centered: true,
        children: [
          PlaceholderView(
            title: l10n.rankingTitle,
            message: l10n.rankingPlaceholder,
            icon: Icons.leaderboard_outlined,
          ),
        ],
      ),
    );
  }
}
