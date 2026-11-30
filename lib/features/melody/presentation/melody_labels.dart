import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/l10n/app_localizations.dart';

extension MelodyLabels on AppLocalizations {
  String melodyPieceName(Melody melody) => switch (melody.id) {
    _ => pieceOdeToJoy,
  };

  /// Who wrote it, and that the version is a simple one.
  String melodyPieceCredit(Melody melody) => switch (melody.id) {
    _ => pieceOdeToJoyCredit,
  };
}
