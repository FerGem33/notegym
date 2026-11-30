import 'dart:async';

import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/app/theme/app_motion.dart';
import 'package:final_proyect/core/audio/piano_audio_scope.dart';
import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:final_proyect/core/haptics.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/appear.dart';
import 'package:final_proyect/core/widgets/exercise/answer_banner.dart';
import 'package:final_proyect/core/widgets/note_names.dart';
import 'package:final_proyect/core/widgets/piano/piano_keyboard.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/progress_bar.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/screen_title.dart';
import 'package:final_proyect/core/widgets/staff/melody_staff_layout.dart';
import 'package:final_proyect/core/widgets/staff/melody_staff_line_view.dart';
import 'package:final_proyect/features/melody/domain/melody_catalog.dart';
import 'package:final_proyect/features/melody/domain/melody_practice.dart';
import 'package:final_proyect/features/melody/presentation/melody_labels.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The one octave on screen. It never moves; any octave is a right answer.
const _keyboardStart = Pitch(NoteLetter.c, 4);

/// Screens shorter than this put the feedback in the top bar.
const _compactHeight = 500.0;

/// From this width a line holds four bars instead of two.
const _wideStaff = 560.0;

/// Free practice with a real piece: listen to it, then play it note by note,
/// without a clock. Nothing is saved, so it uses no profile or progress.
class MelodyScreen extends StatefulWidget {
  const MelodyScreen({super.key});

  @override
  State<MelodyScreen> createState() => _MelodyScreenState();
}

class _MelodyScreenState extends State<MelodyScreen> {
  final Melody _melody = MelodyCatalog.odeToJoy;
  late final _practice = MelodyPractice(_melody);

  /// The sound of each held key, by the key's MIDI number.
  final _sounding = <int, PianoNote>{};

  /// The note being heard while listening; null otherwise.
  int? _listeningAt;
  bool _askingToQuit = false;

  bool get _isListening => _listeningAt != null;

  /// Only while not listening already: the button is "Stop" then.
  void _listen(PianoPlayer piano) {
    piano.playTimed(
      _melody.timeline,
      onNote: (index) {
        if (mounted) setState(() => _listeningAt = index);
      },
      // It can also be stopped while the screen is being rebuilt, such as
      // when it's left, so the change waits.
      onEnd: () => scheduleMicrotask(() {
        if (mounted) setState(() => _listeningAt = null);
      }),
    );
  }

  void _onKeyDown(Pitch key, PianoPlayer? piano) {
    if (_practice.isFinished) return;
    // Sound first, so it isn't late.
    final note = piano?.press(_practice.soundFor(key));
    if (note != null) _sounding[key.midi] = note;
    final feedback = _practice.answer(key)!;
    if (!feedback.correct) AppHaptics.wrongAnswer();
    if (_practice.isFinished) {
      // The piano leaves the screen, so no key will report its release.
      for (final held in _sounding.values) {
        held.release();
      }
      _sounding.clear();
      AppHaptics.roundPassed();
    }
    setState(() {});
  }

  void _restart() => setState(_practice.restart);

  Future<void> _confirmQuit() async {
    if (_askingToQuit) return;
    _askingToQuit = true;
    final l10n = context.l10n;
    final quit = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.melodyQuitTitle),
        content: Text(l10n.melodyQuitMessage),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.quitCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(l10n.quitConfirm),
          ),
        ],
      ),
    );
    _askingToQuit = false;
    if ((quit ?? false) && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final inProgress = _practice.hasStarted && !_practice.isFinished;
    return PopScope(
      canPop: !inProgress,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmQuit();
      },
      child: PianoAudioScope(
        builder: (context, piano, retry) => Scaffold(
          body: _practice.isFinished
              ? _Summary(practice: _practice, onPlayAgain: _restart)
              : _playing(
                  context,
                  piano.value,
                  // Not while a retry is loading.
                  piano.hasError && !piano.isLoading,
                  retry,
                ),
        ),
      ),
    );
  }

  Widget _playing(
    BuildContext context,
    PianoPlayer? piano,
    bool soundFailed,
    VoidCallback retry,
  ) {
    final l10n = context.l10n;
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < _compactHeight;
    final marked = _listeningAt ?? _practice.index;
    final feedback = _practice.feedback;

    final Widget message;
    if (soundFailed) {
      message = _SoundError(onRetry: retry);
    } else if (_isListening) {
      message = _Hint(l10n.melodyListening);
    } else if (feedback == null) {
      message = _Hint(l10n.melodyPrompt);
    } else {
      // Without the octave, which isn't being asked.
      final name = l10n.pitchName(feedback.note);
      message = AnswerBanner(
        // A new one for every key, so it's announced again.
        key: ValueKey(_practice.index + _practice.mistakes),
        correct: feedback.correct,
        message: feedback.correct
            ? l10n.answerCorrect(name)
            : l10n.answerWrong(name),
      );
    }
    // Held to the heading limit, so the staff keeps its room.
    final limited = MediaQuery.withClampedTextScaling(
      maxScaleFactor: ScreenTitle.maxScale,
      child: message,
    );

    final listen = IconButton.filled(
      onPressed: piano == null
          ? null
          : () => _isListening ? piano.stop() : _listen(piano),
      tooltip: _isListening ? l10n.melodyStop : l10n.melodyListen,
      icon: Icon(_isListening ? Icons.stop : Icons.volume_up),
    );
    final count = Semantics(
      label: l10n.challengeNoteOf(_practice.index + 1, _practice.length),
      excludeSemantics: true,
      child: Text(
        '${_practice.index + 1}/${_practice.length}',
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: compact ? AppSpacing.xs : 0,
            ),
            child: Row(
              children: [
                CloseButton(onPressed: () => Navigator.of(context).maybePop()),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: compact
                      ? limited
                      : AppProgressBar(
                          value: _practice.index / _practice.length,
                          height: 10,
                        ),
                ),
                const SizedBox(width: AppSpacing.md),
                count,
                const SizedBox(width: AppSpacing.sm),
                listen,
              ],
            ),
          ),
        ),
        // Only this part scrolls: a scrolling piano would fight the touches.
        Expanded(
          child: SafeArea(
            top: false,
            bottom: false,
            child: _Score(melody: _melody, marked: marked, compact: compact),
          ),
        ),
        if (!compact)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.xs,
              AppSpacing.screenMargin,
              AppSpacing.sm,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Center(child: limited),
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
                height: (size.height * 0.28).clamp(120.0, 210.0),
                child: PianoKeyboard(
                  lowest: _keyboardStart,
                  // While listening, keys would sound over the melody.
                  enabled: !_isListening,
                  // The key is shown only after a wrong one.
                  highlighted: {
                    if (!_isListening && _practice.missedCurrent)
                      _keyboardStart.midi + _practice.expected.midi % 12,
                  },
                  onKeyDown: (key) => _onKeyDown(key, piano),
                  onKeyUp: (key) => _sounding.remove(key.midi)?.release(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The piece's name and its lines of music, scrolled to keep the marked note
/// in view.
class _Score extends StatefulWidget {
  const _Score({
    required this.melody,
    required this.marked,
    required this.compact,
  });

  final Melody melody;
  final int marked;
  final bool compact;

  @override
  State<_Score> createState() => _ScoreState();
}

class _ScoreState extends State<_Score> {
  final _lineKeys = <int, GlobalKey>{};
  int? _shownLine;
  double? _shownWidth;

  void _follow(int line, double width) {
    if (line == _shownLine && width == _shownWidth) return;
    _shownLine = line;
    _shownWidth = width;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _lineKeys[line]?.currentContext;
      if (!mounted || target == null) return;
      final box = target.findRenderObject()!;
      // The title stays in view if the whole first line fits under it.
      final toShowItsEnd = RenderAbstractViewport.of(box)
          .getOffsetToReveal(box, 1)
          .offset;
      if (line == 0 && toShowItsEnd <= 0) {
        Scrollable.of(target).position.jumpTo(0);
        return;
      }
      Scrollable.ensureVisible(
        target,
        // Near the top, so the lines that follow can be read ahead.
        alignment: 0.2,
        duration: AppMotion.of(context, AppMotion.standard),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        const margin = AppSpacing.lg;
        final width = constraints.maxWidth - margin * 2;
        final layout = MelodyStaffLayout(
          melody: widget.melody,
          width: width,
          space: widget.compact ? 10 : (width / 30).clamp(9.0, 12.0),
          barsPerLine: width >= _wideStaff ? 4 : 2,
        );
        final current = layout.lineOf(widget.marked);
        _follow(current, width);

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: margin,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenTitle(
                l10n.melodyPieceName(widget.melody),
                textAlign: TextAlign.center,
              ),
              Text(
                l10n.melodyPieceCredit(widget.melody),
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              for (var line = 0; line < layout.lines.length; line++)
                Container(
                  key: _lineKeys.putIfAbsent(line, GlobalKey.new),
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  child: MelodyStaffLineView(
                    layout: layout,
                    line: line,
                    marked: widget.marked,
                    semanticLabel: line == current
                        ? l10n.melodyStaffCurrentLine(
                            line + 1,
                            layout.lines.length,
                          )
                        : l10n.melodyStaffLine(line + 1, layout.lines.length),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: AppColors.textSecondary),
  );
}

/// The piece can still be practiced without sound.
class _SoundError extends StatelessWidget {
  const _SoundError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(l10n.audioErrorTitle)),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.practice, required this.onPlayAgain});

  final MelodyPractice practice;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    const gap = SizedBox(height: AppSpacing.lg);
    return ScreenBody(
      centered: true,
      children: [
        const Appear(
          duration: AppMotion.slow,
          from: 0.4,
          child: Icon(
            Icons.music_note,
            size: AppSizes.largeIcon,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ScreenTitle(l10n.melodyDoneTitle, textAlign: TextAlign.center),
        gap,
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                Text(
                  l10n.melodyFirstTry(practice.firstTry, practice.length),
                  style: textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.melodyMistakes(practice.mistakes),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        gap,
        Text(l10n.melodyNothingSaved, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(label: l10n.playAgain, onPressed: onPlayAgain),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: () => context.go(Routes.learn),
          child: Text(l10n.backToLearn),
        ),
      ],
    );
  }
}
