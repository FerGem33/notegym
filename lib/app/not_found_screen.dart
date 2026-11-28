import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: ScreenBody(
        centered: true,
        children: [
          ErrorView(
            title: l10n.notFoundTitle,
            message: l10n.notFoundMessage,
            action: PrimaryButton(
              label: l10n.backToLearn,
              onPressed: () => context.go(Routes.learn),
            ),
          ),
        ],
      ),
    );
  }
}
