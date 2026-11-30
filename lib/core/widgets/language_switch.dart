import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/settings/locale_controller.dart';
import 'package:final_proyect/core/widgets/screen_title.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Switches the app language and remembers the choice.
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // The language on screen, whether chosen here or taken from the phone.
    final current = Localizations.localeOf(context).languageCode;

    return Semantics(
      container: true,
      label: l10n.languageLabel,
      child: Center(
        // Limited, so both names stay whole on narrow phones without making
        // the buttons any smaller.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: ScreenTitle.maxScale,
          child: SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
              ButtonSegment(value: 'es', label: Text(l10n.languageSpanish)),
            ],
            selected: {current},
            onSelectionChanged: (selection) => ref
                .read(localeControllerProvider.notifier)
                .select(Locale(selection.single)),
          ),
        ),
      ),
    );
  }
}
