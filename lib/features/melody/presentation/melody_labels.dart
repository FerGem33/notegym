import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/melody/domain/melody_catalog.dart';
import 'package:final_proyect/l10n/app_localizations.dart';

extension MelodyLabels on AppLocalizations {
  /// A piece's name, and its credit: who wrote it and what this version is.
  ({String name, String credit}) _pieceTexts(Melody melody) {
    if (melody.id == MelodyCatalog.odeToJoy.id) {
      return (name: pieceOdeToJoy, credit: pieceOdeToJoyCredit);
    }
    if (melody.id == MelodyCatalog.lanternPath.id) {
      return (name: pieceLanternPath, credit: pieceOriginalCredit);
    }
    if (melody.id == MelodyCatalog.overTheRidge.id) {
      return (name: pieceOverTheRidge, credit: pieceOriginalCredit);
    }
    if (melody.id == MelodyCatalog.minuetInG.id) {
      return (name: pieceMinuetInG, credit: pieceMinuetInGCredit);
    }
    if (melody.id == MelodyCatalog.morningMood.id) {
      return (name: pieceMorningMood, credit: pieceMorningMoodCredit);
    }
    if (melody.id == MelodyCatalog.mountainKing.id) {
      return (name: pieceMountainKing, credit: pieceMountainKingCredit);
    }
    // A test checks that every piece in the catalog has its texts.
    throw ArgumentError.value(melody.id, 'melody', 'Has no texts');
  }

  String melodyPieceName(Melody melody) => _pieceTexts(melody).name;

  String melodyPieceCredit(Melody melody) => _pieceTexts(melody).credit;

  /// Length, time signature and the signs to expect.
  String melodyPieceDetails(Melody melody) {
    final signs = melody.keySignature == KeySignature.oneSharp
        ? melodyKeyOneSharp
        : melody.notes.any((n) => n.pitch.accidental != Accidental.natural)
        ? melodyWithAccidentals
        : melodyNaturalsOnly;
    final time = '${melody.beatsPerBar}/${melody.beatUnit}';
    return melodyDetails(melody.bars.length, time, signs);
  }
}
