import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/placeholder_view.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Temporary full-screen layout shared by the three exercises.
class ExercisePlaceholderScreen extends StatelessWidget {
  const ExercisePlaceholderScreen({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const CloseButton()),
      body: ScreenBody(
        centered: true,
        children: [
          PlaceholderView(title: title, message: message, icon: icon),
          const SizedBox(height: AppSpacing.xxl),
          PrimaryButton(
            label: context.l10n.previewResults,
            onPressed: () => context.pushReplacement(Routes.results),
          ),
        ],
      ),
    );
  }
}
