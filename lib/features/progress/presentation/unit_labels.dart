import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/l10n/app_localizations.dart';

extension UnitLabels on AppLocalizations {
  String unitName(UnitId unit) => switch (unit) {
    UnitId.treble => unitTreble,
    UnitId.bass => unitBass,
    UnitId.accidentals => unitAccidentals,
    UnitId.intervals => intervalsTitle,
    UnitId.chords => chordsTitle,
  };

  /// "Completed", or how many of the passing rounds are done.
  String unitStatus(int rounds) => rounds >= UnitId.roundsToComplete
      ? unitCompleted
      : unitRounds(rounds, UnitId.roundsToComplete);
}
