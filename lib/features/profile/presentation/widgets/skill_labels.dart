import 'package:final_proyect/core/music/chord.dart';
import 'package:final_proyect/core/music/clef.dart';
import 'package:final_proyect/core/music/interval.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/note_names.dart';
import 'package:final_proyect/features/chords/presentation/chord_labels.dart';
import 'package:final_proyect/features/intervals/presentation/interval_labels.dart';
import 'package:final_proyect/features/profile/domain/practice_stats.dart';
import 'package:final_proyect/l10n/app_localizations.dart';

/// Names for stored skill and answer IDs. The IDs must be valid
/// (`SkillIds.isValid`).
extension SkillLabels on AppLocalizations {
  String skillName(String skillId) {
    final parts = skillId.split('_');
    return switch (parts.first) {
      'read' => weakSpotReading(
        pitchNameWithOctave(Pitch.parse(parts[2])),
        switch (Clef.values.byName(parts[1])) {
          Clef.treble => clefTreble,
          Clef.bass => clefBass,
        },
      ),
      'interval' => weakSpotInterval(_intervalFor(parts[1])),
      _ => weakSpotChord(_chordFor(parts[1])),
    };
  }

  /// The name of a wrong answer chosen for [skillId].
  String answerName(String skillId, String answer) =>
      skillId.startsWith(SkillKind.intervals.prefix)
      ? _intervalFor(answer)
      : _chordFor(answer);

  String _intervalFor(String id) => intervalName(
    MusicInterval.values.firstWhere((interval) => interval.id == id),
  );

  String _chordFor(String id) =>
      chordName(ChordQuality.values.firstWhere((quality) => quality.id == id));
}
