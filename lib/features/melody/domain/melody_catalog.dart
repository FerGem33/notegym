import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';

const _a3 = Pitch(NoteLetter.a, 3);
const _bFlat3 = Pitch(NoteLetter.b, 3, Accidental.flat);
const _b3 = Pitch(NoteLetter.b, 3);
const _g3 = Pitch(NoteLetter.g, 3);
const _c4 = Pitch(NoteLetter.c, 4);
const _d4 = Pitch(NoteLetter.d, 4);
const _e4 = Pitch(NoteLetter.e, 4);
const _f4 = Pitch(NoteLetter.f, 4);
const _g4 = Pitch(NoteLetter.g, 4);
const _dSharp4 = Pitch(NoteLetter.d, 4, Accidental.sharp);
const _fSharp4 = Pitch(NoteLetter.f, 4, Accidental.sharp);
const _a4 = Pitch(NoteLetter.a, 4);
const _b4 = Pitch(NoteLetter.b, 4);
const _c5 = Pitch(NoteLetter.c, 5);
const _d5 = Pitch(NoteLetter.d, 5);
const _e5 = Pitch(NoteLetter.e, 5);
const _fSharp5 = Pitch(NoteLetter.f, 5, Accidental.sharp);
const _g5 = Pitch(NoteLetter.g, 5);

MelodyNote _e(Pitch pitch) => MelodyNote(pitch, NoteValue.eighth);
MelodyNote _q(Pitch pitch) => MelodyNote(pitch, NoteValue.quarter);
MelodyNote _dq(Pitch pitch) => MelodyNote(pitch, NoteValue.dottedQuarter);
MelodyNote _h(Pitch pitch) => MelodyNote(pitch, NoteValue.half);
MelodyNote _dh(Pitch pitch) => MelodyNote(pitch, NoteValue.dottedHalf);

// Bars the minuet repeats.
final _minuetOpening = [
  [_q(_d5), _e(_g4), _e(_a4), _e(_b4), _e(_c5)],
  [_q(_d5), _q(_g4), _q(_g4)],
  [_q(_e5), _e(_c5), _e(_d5), _e(_e5), _e(_fSharp5)],
  [_q(_g5), _q(_g4), _q(_g4)],
  [_q(_c5), _e(_d5), _e(_c5), _e(_b4), _e(_a4)],
  [_q(_b4), _e(_c5), _e(_b4), _e(_a4), _e(_g4)],
];

// The four bars of the morning theme.
final _morningFall = [
  _e(_g4), _e(_e4), _e(_d4), _e(_c4), _e(_d4), _e(_e4), //
];
final _morningTheme = [
  _morningFall,
  _morningFall,
  [_e(_g4), _e(_e4), _e(_g4), _e(_a4), _e(_e4), _e(_a4)],
  [_e(_g4), _e(_e4), _e(_d4), _dq(_c4)],
];

// The bar the mountain king theme starts with, and its answer.
final _kingClimb = [
  _e(_a3), _e(_b3), _e(_c4), _e(_d4), _e(_e4), _e(_c4), _q(_e4), //
];
final _kingTheme = [
  _kingClimb,
  [_e(_dSharp4), _e(_b3), _q(_dSharp4), _e(_d4), _e(_bFlat3), _q(_d4)],
  [
    _e(_a3), _e(_b3), _e(_c4), _e(_d4), //
    _e(_e4), _e(_c4), _e(_e4), _e(_a4),
  ],
  [_e(_g4), _e(_e4), _e(_c4), _e(_e4), _h(_g4)],
];

/// The pieces bundled with the app. Origins: docs/MELODIES.md.
abstract final class MelodyCatalog {
  /// Every piece, in the order listed: easier notation first.
  static final all = List<Melody>.unmodifiable([
    odeToJoy,
    lanternPath,
    overTheRidge,
    morningMood,
    minuetInG,
    mountainKing,
  ]);

  static Melody? byId(String id) {
    for (final melody in all) {
      if (melody.id == id) return melody;
    }
    return null;
  }

  /// The main theme of the finale of Beethoven's Ninth Symphony, in the app's
  /// own simple version: in C major, without the tie in the third phrase.
  static final odeToJoy = Melody(
    id: 'ode_to_joy',
    quarter: const Duration(milliseconds: 600),
    bars: [
      // First phrase.
      [_q(_e4), _q(_e4), _q(_f4), _q(_g4)],
      [_q(_g4), _q(_f4), _q(_e4), _q(_d4)],
      [_q(_c4), _q(_c4), _q(_d4), _q(_e4)],
      [_dq(_e4), _e(_d4), _h(_d4)],
      // Second phrase.
      [_q(_e4), _q(_e4), _q(_f4), _q(_g4)],
      [_q(_g4), _q(_f4), _q(_e4), _q(_d4)],
      [_q(_c4), _q(_c4), _q(_d4), _q(_e4)],
      [_dq(_d4), _e(_c4), _h(_c4)],
      // Third phrase.
      [_q(_d4), _q(_d4), _q(_e4), _q(_c4)],
      [_q(_d4), _e(_e4), _e(_f4), _q(_e4), _q(_c4)],
      [_q(_d4), _e(_e4), _e(_f4), _q(_e4), _q(_d4)],
      [_q(_c4), _q(_d4), _h(_g3)],
      // Last phrase.
      [_q(_e4), _q(_e4), _q(_f4), _q(_g4)],
      [_q(_g4), _q(_f4), _q(_e4), _q(_d4)],
      [_q(_c4), _q(_c4), _q(_d4), _q(_e4)],
      [_dq(_d4), _e(_c4), _h(_c4)],
    ],
  );

  /// An original for this app.
  static final lanternPath = Melody(
    id: 'lantern_path',
    quarter: const Duration(milliseconds: 500),
    bars: [
      [_q(_a4), _e(_e4), _e(_a4), _q(_b4), _q(_c5)],
      [_dq(_b4), _e(_a4), _h(_g4)],
      [_q(_f4), _e(_a4), _e(_c5), _q(_d5), _q(_c5)],
      [_h(_b4), _h(_e4)],
      [_q(_a4), _e(_e4), _e(_a4), _q(_b4), _q(_d5)],
      [_dq(_e5), _e(_d5), _h(_c5)],
      [_e(_b4), _e(_c5), _q(_d5), _q(_b4), _q(_g4)],
      [_q(_e4), _q(_g4), _h(_a4)],
    ],
  );

  /// An original for this app.
  static final overTheRidge = Melody(
    id: 'over_the_ridge',
    beatsPerBar: 3,
    quarter: const Duration(milliseconds: 430),
    bars: [
      [_q(_c4), _q(_g4), _q(_e4)],
      [_h(_a4), _q(_g4)],
      [_e(_f4), _e(_g4), _q(_a4), _q(_c5)],
      [_h(_b4), _e(_a4), _e(_b4)],
      [_q(_c5), _q(_g4), _q(_a4)],
      [_h(_f4), _e(_e4), _e(_d4)],
      [_q(_e4), _q(_g4), _q(_d4)],
      [_dh(_c4)],
    ],
  );

  /// The first sixteen bars of the minuet in G major, BWV Anh. 114, in the
  /// app's own simple version without ornaments.
  static final minuetInG = Melody(
    id: 'minuet_in_g',
    beatsPerBar: 3,
    keySignature: KeySignature.oneSharp,
    quarter: const Duration(milliseconds: 500),
    bars: [
      ..._minuetOpening,
      [_q(_fSharp4), _e(_g4), _e(_a4), _e(_b4), _e(_g4)],
      [_dh(_a4)],
      ..._minuetOpening,
      [_q(_a4), _e(_b4), _e(_a4), _e(_g4), _e(_fSharp4)],
      [_dh(_g4)],
    ],
  );

  /// The opening theme of Grieg's "Morning Mood", in the app's own simple
  /// version: in C major, without the sixteenth notes, written twice.
  static final morningMood = Melody(
    id: 'morning_mood',
    beatsPerBar: 6,
    beatUnit: 8,
    // About 60 dotted quarters per minute.
    quarter: const Duration(milliseconds: 660),
    bars: [..._morningTheme, ..._morningTheme],
  );

  /// The main theme of Grieg's piece, in the app's own simple version: in A
  /// minor, written twice.
  static final mountainKing = Melody(
    id: 'mountain_king',
    quarter: const Duration(milliseconds: 500),
    bars: [..._kingTheme, ..._kingTheme],
  );
}
