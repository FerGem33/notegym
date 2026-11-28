import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/app_text_field.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';

/// Debug-only screen to check the shared widgets on a real device.
class ComponentGalleryScreen extends StatelessWidget {
  const ComponentGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sectionStyle = Theme.of(context).textTheme.titleMedium;
    const gap = SizedBox(height: AppSpacing.md);
    const sectionGap = SizedBox(height: AppSpacing.xxl);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.galleryTitle)),
      body: ScreenBody(
        children: [
          Text(l10n.galleryButtons, style: sectionStyle),
          gap,
          PrimaryButton(
            label: l10n.galleryButtonDefault,
            // Enabled so the pressed state can be checked.
            onPressed: () {},
          ),
          gap,
          PrimaryButton(
            label: l10n.galleryButtonLoading,
            onPressed: () {},
            isLoading: true,
          ),
          gap,
          PrimaryButton(label: l10n.galleryButtonDisabled, onPressed: null),
          sectionGap,
          Text(l10n.galleryFields, style: sectionStyle),
          gap,
          AppTextField(
            label: l10n.galleryFieldLabel,
            hint: l10n.galleryFieldHint,
          ),
          gap,
          AppTextField(
            label: l10n.galleryFieldLabel,
            errorText: l10n.galleryFieldError,
          ),
          sectionGap,
          Text(l10n.galleryStates, style: sectionStyle),
          const LoadingView(),
          EmptyView(
            title: l10n.galleryEmptyTitle,
            message: l10n.galleryEmptyMessage,
          ),
          ErrorView(
            title: l10n.galleryErrorTitle,
            message: l10n.galleryErrorMessage,
            onRetry: () {},
          ),
        ],
      ),
    );
  }
}
