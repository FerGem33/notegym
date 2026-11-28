/// Lesson path units, in order. The names are stored in Firestore and listed
/// in firestore.rules.
enum UnitId {
  treble,
  bass,
  accidentals,
  intervals,
  chords;

  /// Passing rounds that complete a unit.
  static const roundsToComplete = 3;
}
