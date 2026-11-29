import 'dart:ui';

import 'package:final_proyect/core/music/pitch.dart';

class PianoKeyGeometry {
  const PianoKeyGeometry(this.pitch, this.rect);

  /// Black keys are spelled as sharps.
  final Pitch pitch;

  /// The full touch area.
  final Rect rect;

  bool get isBlack => pitch.accidental != Accidental.natural;
}

/// Key positions for a run of white keys and the black keys between them.
class PianoLayout {
  PianoLayout({
    required Size size,
    required Pitch lowest,
    required int whiteKeys,
  }) : assert(lowest.accidental == Accidental.natural, 'Start on a white key'),
       assert(whiteKeys > 0) {
    final whiteWidth = size.width / whiteKeys;
    final blackWidth = whiteWidth * blackWidthRatio;
    for (var i = 0; i < whiteKeys; i++) {
      final white = Pitch.fromDiatonicIndex(lowest.diatonicIndex + i);
      whites.add(
        PianoKeyGeometry(
          white,
          Rect.fromLTWH(i * whiteWidth, 0, whiteWidth, size.height),
        ),
      );
      if (white.letter.hasSharpKey && i < whiteKeys - 1) {
        blacks.add(
          PianoKeyGeometry(
            Pitch(white.letter, white.octave, Accidental.sharp),
            Rect.fromLTWH(
              (i + 1) * whiteWidth - blackWidth / 2,
              0,
              blackWidth,
              size.height * blackHeightRatio,
            ),
          ),
        );
      }
    }
  }

  static const blackWidthRatio = 0.64;
  static const blackHeightRatio = 0.62;

  final whites = <PianoKeyGeometry>[];
  final blacks = <PianoKeyGeometry>[];

  /// The key under [position]; black keys are on top.
  PianoKeyGeometry? keyAt(Offset position) {
    for (final key in blacks.followedBy(whites)) {
      if (key.rect.contains(position)) return key;
    }
    return null;
  }
}
