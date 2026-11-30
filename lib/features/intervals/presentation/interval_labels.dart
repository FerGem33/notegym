import 'package:final_proyect/core/music/interval.dart';
import 'package:final_proyect/l10n/app_localizations.dart';

extension IntervalLabels on AppLocalizations {
  String intervalName(MusicInterval interval) => switch (interval) {
    MusicInterval.minorSecond => intervalMinorSecond,
    MusicInterval.majorSecond => intervalMajorSecond,
    MusicInterval.minorThird => intervalMinorThird,
    MusicInterval.majorThird => intervalMajorThird,
    MusicInterval.perfectFourth => intervalPerfectFourth,
    MusicInterval.tritone => intervalTritone,
    MusicInterval.perfectFifth => intervalPerfectFifth,
    MusicInterval.minorSixth => intervalMinorSixth,
    MusicInterval.majorSixth => intervalMajorSixth,
    MusicInterval.minorSeventh => intervalMinorSeventh,
    MusicInterval.majorSeventh => intervalMajorSeventh,
    MusicInterval.octave => intervalOctave,
  };
}
