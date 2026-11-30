import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/progress/presentation/unit_labels.dart';
import 'package:final_proyect/l10n/app_localizations.dart';

extension ReadingLabels on AppLocalizations {
  String readingTitle(ReadingContent content) => unitName(content.unit);

  String readingSummary(ReadingContent content) => switch (content) {
    ReadingContent.treble => readingTrebleSummary,
    ReadingContent.bass => readingBassSummary,
    ReadingContent.accidentals => readingAccidentalsSummary,
  };
}
