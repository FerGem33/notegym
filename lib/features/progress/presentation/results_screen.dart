import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/placeholder_view.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder. Phase 6 shows real round results.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: ScreenBody(
        centered: true,
        children: [
          PlaceholderView(
            title: l10n.resultsTitle,
            message: l10n.resultsPlaceholder,
            icon: Icons.emoji_events_outlined,
          ),
          const SizedBox(height: AppSpacing.xxl),
          PrimaryButton(
            label: l10n.backToLearn,
            onPressed: () => context.go(Routes.learn),
          ),
        ],
      ),
    );
  }
}
