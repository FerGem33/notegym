import 'package:final_proyect/core/music/chord.dart';
import 'package:final_proyect/l10n/app_localizations.dart';

extension ChordLabels on AppLocalizations {
  String chordName(ChordQuality quality) => switch (quality) {
    ChordQuality.major => chordMajor,
    ChordQuality.minor => chordMinor,
    ChordQuality.diminished => chordDiminished,
    ChordQuality.augmented => chordAugmented,
  };
}
