import 'dart:async';

import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/audio/audio_providers.dart';
import 'package:final_proyect/core/audio/piano_audio_scope.dart';
import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/note_names.dart';
import 'package:final_proyect/core/widgets/piano/piano_keyboard.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/staff/staff_view.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/features/home/domain/daily_challenge.dart';
import 'package:final_proyect/features/note_reading/domain/note_round.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/note_reading/presentation/note_round_controller.dart';
import 'package:final_proyect/features/note_reading/presentation/reading_labels.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The one octave on screen. It never moves; any octave is a right answer.
const _keyboardStart = Pitch(NoteLetter.c, 4);

/// Screens shorter than this put the staff beside the question.
const _compactHeight = 500.0;

/// A timed note reading round: one reading unit, or the daily challenge.
class NoteRoundScreen extends ConsumerStatefulWidget {
  const NoteRoundScreen({super.key, required ReadingContent this.content})
    : challenge = null;

  const NoteRoundScreen.dailyChallenge({
    super.key,
    required DailyChallenge this.challenge,
  }) : content = null;

  /// Null in the daily challenge.
  final ReadingContent? content;
  final DailyChallenge? challenge;

  @override
  ConsumerState<NoteRoundScreen> createState() => _NoteRoundScreenState();
}

class _NoteRoundScreenState extends ConsumerState<NoteRoundScreen> {
  late final NoteRoundController _controller;
  late final AppLifecycleListener _lifecycle;

  /// The sound of each held key, by the key's MIDI number.
  final _sounding = <int, PianoNote>{};
  bool _finished = false;
  bool _askingToQuit = false;

  NoteRound get _round => _controller.round;

  bool get _inForeground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  @override
  void initState() {
    super.initState();
    _controller = NoteRoundController(switch (widget.challenge) {
      final challenge? => NoteRound.dailyChallenge(
        date: challenge.date,
        questions: challenge.questions,
      ),
      null => NoteRound(widget.content!, ref.read(roundRandomProvider)),
    })..addListener(_onRoundChanged);
    // The clock stops as soon as the app leaves the foreground, and waits for
    // the player to resume.
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state != AppLifecycleState.resumed) _controller.pause();
      },
    );
    // The clock starts once the sounds are ready.
    ref.listenManual(pianoPlayerProvider, (_, next) {
      if (next.hasValue) scheduleMicrotask(_start);
    }, fireImmediately: true);
  }

  void _start() {
    if (!mounted) return;
    _controller.start();
    if (!_inForeground) _controller.pause();
  }

  void _onRoundChanged() {
    if (_round.phase == RoundPhase.finished && !_finished) {
      _finished = true;
      // Not awaited: the results screen follows the saving.
      unawaited(
        ref
            .read(lastRoundProvider.notifier)
            .finish(
              _round.result,
              replayPath: switch (widget.content) {
                final content? => Routes.noteRound(content.name),
                null => Routes.dailyChallenge,
              },
            ),
      );
      context.pushReplacement(Routes.results);
      return;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmQuit() async {
    if (_askingToQuit) return;
    _askingToQuit = true;
    final wasPlaying = _round.phase == RoundPhase.playing;
    _controller.pause();
    final l10n = context.l10n;
    final quit = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.quitTitle),
        content: Text(l10n.quitMessage),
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
    if (!mounted) return;
    if (quit ?? false) {
      // Nothing is saved.
      context.pop();
    } else if (wasPlaying && _inForeground) {
      _controller.resume();
    }
  }

  void _onKeyDown(Pitch key, PianoPlayer? piano) {
    // Heard in the octave of the note on the staff. Sound first, so it isn't
    // late.
    final note = piano?.press(_round.question.soundFor(key));
    if (note != null) _sounding[key.midi] = note;
    final feedback = _controller.answer(key);
    if (feedback != null && !feedback.correct) HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final inRound =
        _round.phase == RoundPhase.playing || _round.phase == RoundPhase.paused;

    return PopScope(
      // Leaving a started round asks first.
      canPop: !inRound,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmQuit();
      },
      child: PianoAudioScope(
        builder: (context, piano, retry) => Scaffold(
          body: switch (_round.phase) {
            RoundPhase.ready => _Preparing(
              title: switch (widget.content) {
                final content? => context.l10n.readingTitle(content),
                null => context.l10n.challengeTitle,
              },
              piano: piano,
              onRetry: retry,
              onPlaySilently: _start,
            ),
            _ => _playing(context, piano.value),
          },
        ),
      ),
    );
  }

  Widget _playing(BuildContext context, PianoPlayer? piano) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < _compactHeight;
    final paused = _round.phase == RoundPhase.paused;
    final feedback = _round.feedback;

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: _TimeBar(
            remaining: _round.remaining,
            onClose: () => Navigator.of(context).maybePop(),
          ),
        ),
        // Only this part scrolls: a scrolling piano would fight the touches.
        Expanded(
          child: SafeArea(
            top: false,
            bottom: false,
            child: paused
                // The note is hidden, so pausing gives no extra time.
                ? _Paused(onResume: _controller.resume)
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenMargin,
                      vertical: AppSpacing.sm,
                    ),
                    child: _Question(round: _round, compact: compact),
                  ),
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
                  enabled: !paused,
                  highlighted: {
                    if (feedback != null)
                      _keyboardStart.midi + _round.question.keyClass,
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

class _Preparing extends StatelessWidget {
  const _Preparing({
    required this.title,
    required this.piano,
    required this.onRetry,
    required this.onPlaySilently,
  });

  final String title;
  final AsyncValue<PianoPlayer> piano;
  final VoidCallback onRetry;
  final VoidCallback onPlaySilently;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failed = piano.hasError && !piano.isLoading;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        child: Column(
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: CloseButton(),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (failed) ...[
              ErrorView(
                title: l10n.audioErrorTitle,
                message: l10n.audioErrorMessage,
                onRetry: onRetry,
              ),
              TextButton(
                onPressed: onPlaySilently,
                child: Text(l10n.playWithoutSound),
              ),
            ] else
              const LoadingView(),
          ],
        ),
      ),
    );
  }
}

class _TimeBar extends StatelessWidget {
  const _TimeBar({required this.remaining, required this.onClose});

  final Duration remaining;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    // Rounded up, so 0:00 only shows when the time is over.
    final seconds = (remaining.inMilliseconds / 1000).ceil();
    final clock =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          CloseButton(onPressed: onClose),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ExcludeSemantics(
              child: LinearProgressIndicator(
                value:
                    remaining.inMilliseconds / NoteRound.length.inMilliseconds,
                minHeight: 10,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Semantics(
            label: context.l10n.secondsLeft(seconds),
            excludeSemantics: true,
            child: Text(clock, style: Theme.of(context).textTheme.titleSmall),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.round, required this.compact});

  final NoteRound round;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final feedback = round.feedback;

    final staff = StaffView(
      clef: round.question.clef,
      note: round.question.pitch,
      height: compact ? 130 : 192,
      noteColor: switch (feedback?.correct) {
        null => AppColors.accent,
        true => AppColors.success,
        false => AppColors.error,
      },
    );
    final title = Text(l10n.readingQuestion, style: textTheme.titleLarge);
    final scoreText = l10n.readingScore(round.correct, round.run);
    final score = Text(switch (round.questionCount) {
      // The note on screen: after answering it, still that one.
      final total? =>
        '${l10n.challengeNoteOf(round.answered + (feedback == null ? 1 : 0), total)}'
            ' · $scoreText',
      null => scoreText,
    }, style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary));
    final banner = _FeedbackBanner(round: round);

    if (compact) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: staff),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [title, score, const SizedBox(height: 8), banner],
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        score,
        const SizedBox(height: AppSpacing.md),
        staff,
        const SizedBox(height: AppSpacing.md),
        banner,
      ],
    );
  }
}

/// Right or wrong, with an icon and text as well as color.
class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.round});

  final NoteRound round;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final feedback = round.feedback;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget content = const SizedBox(width: double.infinity, height: 56);
    if (feedback != null) {
      final correct = feedback.correct;
      final color = correct ? AppColors.success : AppColors.error;
      // Without the octave, which isn't being asked.
      final name = l10n.pitchName(round.question.pitch);
      content = Container(
        key: ValueKey(round.answered),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(
          children: [
            Icon(correct ? Icons.check_circle : Icons.cancel, color: color),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                correct ? l10n.answerCorrect(name) : l10n.answerWrong(name),
              ),
            ),
          ],
        ),
      );
    }
    return Semantics(
      container: true,
      liveRegion: true,
      child: AnimatedSwitcher(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 150),
        child: content,
      ),
    );
  }
}

class _Paused extends StatelessWidget {
  const _Paused({required this.onResume});

  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenMargin,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.pausedTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(label: l10n.resume, onPressed: onResume),
          ],
        ),
      ),
    );
  }
}
