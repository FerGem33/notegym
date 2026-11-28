import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/exercise_placeholder_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder. The exercise is built in a later phase.
class IntervalsScreen extends StatelessWidget {
  const IntervalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ExercisePlaceholderScreen(
      title: l10n.intervalsTitle,
      message: l10n.intervalsPlaceholder,
      icon: Icons.hearing,
    );
  }
}
