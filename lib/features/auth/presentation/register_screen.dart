import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/placeholder_view.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder. Phase 2 adds the form and authentication.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: ScreenBody(
        centered: true,
        children: [
          PlaceholderView(
            title: l10n.registerTitle,
            message: l10n.registerPlaceholder,
            icon: Icons.person_add_outlined,
          ),
          const SizedBox(height: AppSpacing.xxl),
          TextButton(
            onPressed: () => context.go(Routes.login),
            child: Text(l10n.registerBackToLogin),
          ),
        ],
      ),
    );
  }
}
