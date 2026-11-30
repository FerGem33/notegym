import 'dart:math';

import 'package:final_proyect/features/note_reading/domain/note_round.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/progress/domain/lesson_path.dart';
import 'package:final_proyect/features/progress/domain/scoring.dart';

/// The day's notes, worked out from the date and the unlocked reading units, so
/// every attempt on a day asks the same ones. Unlocking a reading unit changes
/// them.
class DailyChallenge {
  DailyChallenge._(this.date, this.contents, this.questions);

  factory DailyChallenge.forDay(String date, LessonPath path) {
    final contents = [
      for (final content in ReadingContent.values)
        if (path.isUnlocked(content.unit)) content,
    ];
    // `2026-11-29` seeds with 20261129.
    final random = Random(int.parse(date.replaceAll('-', '')));
    final generator = QuestionGenerator.from([
      for (final content in contents) ...content.questions,
    ], random);
    return DailyChallenge._(
      date,
      List.unmodifiable(contents),
      List.unmodifiable([
        for (var i = 0; i < Scoring.challengeNotes; i++) generator.next(),
      ]),
    );
  }

  /// A `YYYY-MM-DD` key for the local day.
  final String date;

  /// The unlocked reading units the notes come from. Never empty: the first
  /// unit is always unlocked.
  final List<ReadingContent> contents;
  final List<ReadingQuestion> questions;
}
