import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/exercise_placeholder_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder. The exercise is built in a later phase.
class ChordsScreen extends StatelessWidget {
  const ChordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ExercisePlaceholderScreen(
      title: l10n.chordsTitle,
      message: l10n.chordsPlaceholder,
      icon: Icons.piano,
    );
  }
}
