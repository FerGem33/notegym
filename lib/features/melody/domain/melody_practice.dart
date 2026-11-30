import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';

/// The result of the last key pressed.
class MelodyFeedback {
  const MelodyFeedback({required this.note, required this.correct});

  /// The note that was asked, whether or not the key was right.
  final Pitch note;
  final bool correct;
}

/// Going through a melody one note at a time, without a clock. Nothing is
/// saved.
class MelodyPractice {
  MelodyPractice(Melody melody) : _notes = melody.notes;

  final List<MelodyNote> _notes;
  int _index = 0;
  int _mistakes = 0;
  int _firstTry = 0;
  bool _missedCurrent = false;
  MelodyFeedback? _feedback;

  int get length => _notes.length;

  /// The note to play next; [length] once finished.
  int get index => _index;
  bool get isFinished => _index == length;

  /// Whether anything would be lost by leaving.
  bool get hasStarted => _index > 0 || _mistakes > 0;

  /// Every wrong key counts, also several on the same note.
  int get mistakes => _mistakes;

  /// Notes whose first key was right.
  int get firstTry => _firstTry;

  MelodyFeedback? get feedback => _feedback;

  /// The current note. Not valid once finished.
  Pitch get expected => _notes[_index].pitch;

  /// Whether the current note already got a wrong key, so its key is shown.
  bool get missedCurrent => _missedCurrent;

  /// The pitch a pressed [key] must sound like: its name in the octave of the
  /// current note, whatever octave the piano stands for.
  Pitch soundFor(Pitch key) =>
      Pitch.fromMidi(expected.midi - expected.midi % 12 + key.midi % 12);

  /// Any octave is right. Returns null once finished.
  MelodyFeedback? answer(Pitch key) {
    if (isFinished) return null;
    final note = expected;
    final correct = key.midi % 12 == note.midi % 12;
    if (correct) {
      if (!_missedCurrent) _firstTry++;
      _missedCurrent = false;
      _index++;
    } else {
      _mistakes++;
      _missedCurrent = true;
    }
    return _feedback = MelodyFeedback(note: note, correct: correct);
  }

  void restart() {
    _index = 0;
    _mistakes = 0;
    _firstTry = 0;
    _missedCurrent = false;
    _feedback = null;
  }
}
