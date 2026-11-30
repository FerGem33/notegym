import 'dart:async';

import 'package:final_proyect/core/audio/audio_engine.dart';
import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';

/// A note held down, like a key. It sounds until [release] is called.
class PianoNote {
  PianoNote._(this._engine, this._sound) {
    _minimumTimer = Timer(PianoPlayer.minimumHold, () {
      _heldLongEnough = true;
      _dampIfDone();
    });
  }

  final AudioEngine _engine;
  final Object _sound;
  late final Timer _minimumTimer;
  bool _heldLongEnough = false;
  bool _released = false;
  bool _ended = false;

  /// Lets go: the note fades out, once it has lasted
  /// [PianoPlayer.minimumHold], so quick taps are still heard.
  void release() {
    _released = true;
    _dampIfDone();
  }

  void _dampIfDone() {
    if (_ended || !_released || !_heldLongEnough) return;
    _ended = true;
    _engine.fadeOut(_sound, PianoPlayer.releaseFade);
  }

  /// Everything is being stopped, so there is nothing left to damp.
  void _cancel() {
    _ended = true;
    _minimumTimer.cancel();
  }
}

/// Plays piano notes, sequences and chords. The caller chooses each pitch; it
/// need not match the key that was touched.
///
/// It only sounds while at least one screen is attached, so nothing can start
/// after the app is hidden or the screen is left. The play methods return
/// false, and play nothing, in that case or if a pitch has no sample.
class PianoPlayer {
  PianoPlayer(this._engine);

  /// The shortest a pressed note lasts before it can fade.
  static const minimumHold = Duration(milliseconds: 500);

  /// How long a released note takes to fade out.
  static const releaseFade = Duration(milliseconds: 250);

  /// How a melody's note ends: short enough to keep the rhythm clear.
  static const timedFade = Duration(milliseconds: 120);

  /// Time between the starts of two notes in a sequence.
  static const defaultInterval = Duration(milliseconds: 800);

  final AudioEngine _engine;
  final _listeners = <Object>{};
  final _pending = <Timer>[];
  final _notes = <PianoNote>{};

  /// Tells the caller of [playTimed] that its playback is over.
  void Function()? _onTimedEnd;

  bool get isActive => _listeners.isNotEmpty;

  /// Call while [screen] is visible.
  void attach(Object screen) {
    final wasActive = isActive;
    _listeners.add(screen);
    if (!wasActive) _engine.keepOutputOpen(true);
  }

  /// Call when [screen] is left or hidden. Stops all sound.
  void detach(Object screen) {
    if (!_listeners.remove(screen)) return;
    stop();
    if (!isActive) _engine.keepOutputOpen(false);
  }

  /// Starts a note that fades out when released, for touched keys. Returns
  /// null, and plays nothing, if it can't sound. Like [playNote], it doesn't
  /// cut off other sounds.
  PianoNote? press(Pitch pitch) {
    if (!isActive || !PianoSamples.covers(pitch)) return null;
    final sound = _engine.play(PianoSamples.voiceFor(pitch));
    if (sound == null) return null;
    // Notes already faded out are no longer needed.
    _notes.removeWhere((note) => note._ended);
    final note = PianoNote._(_engine, sound);
    _notes.add(note);
    return note;
  }

  /// Plays a whole note, without cutting off what is already sounding.
  bool playNote(Pitch pitch) {
    if (!isActive || !PianoSamples.covers(pitch)) return false;
    _engine.play(PianoSamples.voiceFor(pitch));
    return true;
  }

  /// Replaces whatever is sounding with [pitches], one after another.
  bool playSequence(
    List<Pitch> pitches, {
    Duration interval = defaultInterval,
  }) {
    if (!_canReplace(pitches)) return false;
    stop();
    _engine.play(PianoSamples.voiceFor(pitches.first));
    for (var i = 1; i < pitches.length; i++) {
      final voice = PianoSamples.voiceFor(pitches[i]);
      _pending.add(Timer(interval * i, () => _engine.play(voice)));
    }
    return true;
  }

  /// Replaces whatever is sounding with [notes], each at its own time and for
  /// its own length. [onNote] gets a note's index as it starts. [onEnd] runs
  /// once, when the last note ends or the playback is stopped, even from
  /// outside, such as by leaving the screen.
  bool playTimed(
    List<TimedNote> notes, {
    void Function(int index)? onNote,
    void Function()? onEnd,
  }) {
    if (!_canReplace([for (final note in notes) note.pitch])) return false;
    stop();
    _onTimedEnd = onEnd;

    void at(Duration time, void Function() action) {
      if (time == Duration.zero) {
        action();
      } else {
        _pending.add(Timer(time, action));
      }
    }

    var end = Duration.zero;
    for (final (index, note) in notes.indexed) {
      final voice = PianoSamples.voiceFor(note.pitch);
      Object? sound;
      at(note.start, () {
        sound = _engine.play(voice);
        onNote?.call(index);
      });
      final noteEnd = note.start + note.length;
      at(noteEnd, () {
        if (sound case final sound?) _engine.fadeOut(sound, timedFade);
      });
      if (noteEnd > end) end = noteEnd;
    }
    at(end, _endTimed);
    return true;
  }

  void _endTimed() {
    final onEnd = _onTimedEnd;
    _onTimedEnd = null;
    onEnd?.call();
  }

  /// Replaces whatever is sounding with [pitches], all at once.
  bool playChord(List<Pitch> pitches) {
    if (!_canReplace(pitches)) return false;
    stop();
    _engine.playTogether([for (final p in pitches) PianoSamples.voiceFor(p)]);
    return true;
  }

  /// Silences everything and cancels notes still to come.
  void stop() {
    for (final timer in _pending) {
      timer.cancel();
    }
    _pending.clear();
    for (final note in _notes) {
      note._cancel();
    }
    _notes.clear();
    _engine.stopAll();
    _endTimed();
  }

  // A chord or interval with a missing note would be a different one.
  bool _canReplace(List<Pitch> pitches) =>
      isActive && pitches.isNotEmpty && pitches.every(PianoSamples.covers);
}
