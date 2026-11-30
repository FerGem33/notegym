import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';

const _g3 = Pitch(NoteLetter.g, 3);
const _c4 = Pitch(NoteLetter.c, 4);
const _d4 = Pitch(NoteLetter.d, 4);
const _e4 = Pitch(NoteLetter.e, 4);
const _f4 = Pitch(NoteLetter.f, 4);
const _g4 = Pitch(NoteLetter.g, 4);

MelodyNote _e(Pitch pitch) => MelodyNote(pitch, NoteValue.eighth);
MelodyNote _q(Pitch pitch) => MelodyNote(pitch, NoteValue.quarter);
MelodyNote _dq(Pitch pitch) => MelodyNote(pitch, NoteValue.dottedQuarter);
MelodyNote _h(Pitch pitch) => MelodyNote(pitch, NoteValue.half);

/// The pieces bundled with the app. Origins: docs/MELODIES.md.
abstract final class MelodyCatalog {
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
}
