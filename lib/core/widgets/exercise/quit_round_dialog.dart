import 'package:final_proyect/core/l10n_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before leaving a round, which isn't saved. True to quit.
Future<bool> confirmQuitRound(BuildContext context) async {
  final l10n = context.l10n;
  final quit = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(l10n.quitTitle),
      content: Text(l10n.quitMessage),
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(l10n.quitCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          child: Text(l10n.quitConfirm),
        ),
      ],
    ),
  );
  return quit ?? false;
}
