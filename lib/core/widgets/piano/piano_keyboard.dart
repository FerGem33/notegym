import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/haptics.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/note_names.dart';
import 'package:final_proyect/core/widgets/piano/piano_layout.dart';
import 'package:flutter/rendering.dart' show OrdinalSortKey;
import 'package:material_ui/material_ui.dart';

/// A multi-touch piano that fills its parent.
///
/// Raw pointers are tracked, so any number of fingers can hold keys. A finger
/// keeps its first key until lifted: sliding doesn't play neighbors. Don't put
/// the piano inside something scrollable.
class PianoKeyboard extends StatefulWidget {
  const PianoKeyboard({
    super.key,
    required this.lowest,
    this.whiteKeys = 7,
    this.onKeyDown,
    this.onKeyUp,
    this.highlighted = const {},
    this.enabled = true,
  });

  /// The first white key.
  final Pitch lowest;
  final int whiteKeys;

  /// Called when a key goes from free to held. Black keys arrive spelled as
  /// sharps, so compare [Pitch.midi] to check an answer.
  final ValueChanged<Pitch>? onKeyDown;

  /// Called when the last finger leaves a key.
  final ValueChanged<Pitch>? onKeyUp;

  /// MIDI numbers of keys to mark.
  final Set<int> highlighted;

  /// When false, new presses are ignored.
  final bool enabled;

  @override
  State<PianoKeyboard> createState() => _PianoKeyboardState();
}

class _PianoKeyboardState extends State<PianoKeyboard> {
  /// Pointer ID to the MIDI number it holds.
  final _held = <int, int>{};

  void _press(int pointer, Pitch pitch) {
    final alreadyHeld = _held.containsValue(pitch.midi);
    setState(() => _held[pointer] = pitch.midi);
    if (alreadyHeld) return;
    AppHaptics.keyPress();
    widget.onKeyDown?.call(pitch);
  }

  void _release(int pointer) {
    final midi = _held[pointer];
    if (midi == null) return;
    setState(() => _held.remove(pointer));
    if (!_held.containsValue(midi)) {
      widget.onKeyUp?.call(Pitch.fromMidi(midi));
    }
  }

  /// A screen reader tap: press and release at once.
  void _activate(Pitch pitch) {
    widget.onKeyDown?.call(pitch);
    widget.onKeyUp?.call(pitch);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = PianoLayout(
          size: constraints.biggest,
          lowest: widget.lowest,
          whiteKeys: widget.whiteKeys,
        );
        final pressed = _held.values.toSet();

        Widget key(PianoKeyGeometry geometry) {
          final midi = geometry.pitch.midi;
          return Positioned.fromRect(
            key: ValueKey('piano-key-$midi'),
            rect: geometry.rect,
            child: Semantics(
              container: true,
              button: true,
              enabled: widget.enabled,
              selected: widget.highlighted.contains(midi),
              label: context.l10n.pianoKeyName(midi),
              sortKey: OrdinalSortKey(midi.toDouble()),
              onTap: widget.enabled ? () => _activate(geometry.pitch) : null,
              child: PianoKeyFace(
                pitch: geometry.pitch,
                isPressed: pressed.contains(midi),
                isHighlighted: widget.highlighted.contains(midi),
              ),
            ),
          );
        }

        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) {
            if (!widget.enabled) return;
            final touched = layout.keyAt(event.localPosition);
            if (touched != null) _press(event.pointer, touched.pitch);
          },
          onPointerUp: (event) => _release(event.pointer),
          onPointerCancel: (event) => _release(event.pointer),
          // Black keys last, so they draw on top.
          child: Stack(
            children: [...layout.whites.map(key), ...layout.blacks.map(key)],
          ),
        );
      },
    );
  }
}

/// How one key looks. White keys show their name.
class PianoKeyFace extends StatelessWidget {
  const PianoKeyFace({
    super.key,
    required this.pitch,
    required this.isPressed,
    required this.isHighlighted,
  });

  final Pitch pitch;
  final bool isPressed;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final isBlack = pitch.accidental != Accidental.natural;
    final (fill, ink) = isPressed
        ? (AppColors.primaryAction, const Color(0xFFFFFFFF))
        : isHighlighted
        ? (AppColors.accent, AppColors.onAccent)
        : isBlack
        ? (AppColors.blackKey, AppColors.textPrimary)
        : (AppColors.textPrimary, AppColors.blackKey);
    const corner = Radius.circular(AppSpacing.sm);

    return Padding(
      // The gap between keys is only visual; touches still count.
      padding: EdgeInsets.symmetric(horizontal: isBlack ? 0 : 1),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          border: isBlack
              ? Border.all(color: AppColors.surfaceDeep, width: 1.5)
              : null,
          borderRadius: const BorderRadius.vertical(bottom: corner),
        ),
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, AppSpacing.sm),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // A mark as well as color.
                if (isHighlighted)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Icon(Icons.circle, size: 10, color: ink),
                  ),
                if (!isBlack)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.l10n.letterName(pitch.letter),
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: ink),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
