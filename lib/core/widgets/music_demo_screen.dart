import 'dart:math';

import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/music/clef.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/note_names.dart';
import 'package:final_proyect/core/widgets/piano/piano_keyboard.dart';
import 'package:final_proyect/core/widgets/staff/staff_view.dart';
import 'package:material_ui/material_ui.dart';

/// Debug-only screen to check the staff and piano on a real device. Tapping a
/// key writes it on the staff; nothing is scored or played.
class MusicDemoScreen extends StatefulWidget {
  const MusicDemoScreen({super.key});

  @override
  State<MusicDemoScreen> createState() => _MusicDemoScreenState();
}

class _MusicDemoScreenState extends State<MusicDemoScreen> {
  /// Screens at least this wide show two octaves.
  static const _twoOctaveWidth = 600.0;

  Clef _clef = Clef.treble;
  late Pitch _note = _clef.readingNotes.first;
  late int _octave = _note.octave;
  bool _flats = false;
  final _held = <int>{};

  /// Octaves with at least one note this staff can draw.
  List<int> get _octaves => _clef == Clef.treble ? [4, 5] : [2, 3, 4];

  void _selectClef(Clef clef) => setState(() {
    _clef = clef;
    _note = clef.readingNotes.first;
    _octave = _note.octave;
  });

  void _step(int offset) => setState(() {
    final notes = _clef.readingNotes;
    // From any note, move to the neighbor in the reading range.
    final current = notes.indexWhere(
      (note) => note.diatonicIndex >= _note.diatonicIndex,
    );
    final start = current < 0 ? notes.length - 1 : current;
    _note = notes[(start + offset) % notes.length];
    _octave = _note.octave;
  });

  Pitch _spell(int midi) => Pitch.fromMidi(midi, preferFlats: _flats);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final size = MediaQuery.sizeOf(context);
    final twoOctaves = size.width >= _twoOctaveWidth;
    const gap = SizedBox(height: AppSpacing.md);

    final heldNames = (_held.toList()..sort())
        .map((midi) => l10n.pitchNameWithOctave(_spell(midi)))
        .join(', ');
    final drawable = _clef.canDraw(_note);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.musicDemoTitle)),
      body: Column(
        children: [
          // Only this part scrolls: a scrolling piano would fight the touches.
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Center(
                  child: SegmentedButton<Clef>(
                    segments: [
                      ButtonSegment(
                        value: Clef.treble,
                        label: Text(l10n.clefTreble),
                      ),
                      ButtonSegment(
                        value: Clef.bass,
                        label: Text(l10n.clefBass),
                      ),
                    ],
                    selected: {_clef},
                    onSelectionChanged: (value) => _selectClef(value.single),
                  ),
                ),
                gap,
                StaffView(clef: _clef, note: drawable ? _note : null),
                gap,
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _step(-1),
                      tooltip: l10n.demoPreviousNote,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        l10n.pitchNameWithOctave(_note),
                        key: const ValueKey('demo-note-name'),
                        style: textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _step(1),
                      tooltip: l10n.demoNextNote,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                if (!drawable)
                  Text(
                    l10n.demoOutsideStaff,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.accent,
                    ),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.demoUseFlats),
                  value: _flats,
                  onChanged: (value) => setState(() {
                    _flats = value;
                    _note = _spell(_note.midi);
                  }),
                ),
                Text(
                  _held.isEmpty
                      ? l10n.demoNoKeysHeld
                      : l10n.demoKeysHeld(_held.length, heldNames),
                  key: const ValueKey('demo-held-keys'),
                ),
                gap,
                Text(l10n.demoOctave, style: textTheme.labelMedium),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: SegmentedButton<int>(
                    segments: [
                      for (final octave in _octaves)
                        ButtonSegment(value: octave, label: Text('$octave')),
                    ],
                    selected: {_octave},
                    onSelectionChanged: (value) =>
                        setState(() => _octave = value.single),
                  ),
                ),
              ],
            ),
          ),
          ColoredBox(
            color: AppColors.surfaceDeep,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.sm,
                ),
                child: SizedBox(
                  // Shorter in landscape, so the staff stays reachable.
                  height: max(130, min(210, size.height * 0.34)),
                  child: PianoKeyboard(
                    lowest: Pitch(NoteLetter.c, _octave),
                    whiteKeys: twoOctaves ? 14 : 7,
                    highlighted: {_note.midi},
                    onKeyDown: (pitch) => setState(() {
                      _held.add(pitch.midi);
                      _note = _spell(pitch.midi);
                    }),
                    onKeyUp: (pitch) =>
                        setState(() => _held.remove(pitch.midi)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
