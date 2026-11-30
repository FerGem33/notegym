import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/app_logo.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/screen_title.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shown while the saved session loads, so Log in doesn't flash.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider);
    return Scaffold(
      body: ScreenBody(
        centered: true,
        children: [
          const Center(child: AppLogo(size: 128)),
          const SizedBox(height: AppSpacing.sm),
          ScreenTitle(l10n.appName, textAlign: TextAlign.center),
          if (session.hasError && !session.isLoading)
            ErrorView(
              title: l10n.sessionErrorTitle,
              message: l10n.sessionErrorMessage,
              onRetry: () => ref.invalidate(sessionProvider),
            )
          else
            const LoadingView(),
        ],
      ),
    );
  }
}
