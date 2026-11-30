import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/features/home/domain/daily_challenge.dart';
import 'package:final_proyect/features/note_reading/presentation/note_round_screen.dart';
import 'package:final_proyect/features/progress/domain/date_keys.dart';
import 'package:final_proyect/features/progress/presentation/lesson_path_provider.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Builds today's challenge once the unlocked units are known, then plays it.
class DailyChallengeScreen extends ConsumerStatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  ConsumerState<DailyChallengeScreen> createState() =>
      _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends ConsumerState<DailyChallengeScreen> {
  /// Fixed for the whole round, even past midnight.
  DailyChallenge? _challenge;

  @override
  Widget build(BuildContext context) {
    if (_challenge == null) {
      final path = ref.watch(lessonPathProvider);
      if (path != null) {
        _challenge = DailyChallenge.forDay(
          dateKey(ref.read(clockProvider)()),
          path,
        );
      }
    }
    if (_challenge case final challenge?) {
      return NoteRoundScreen.dailyChallenge(challenge: challenge);
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.challengeTitle)),
      body: const ScreenBody(centered: true, children: [LoadingView()]),
    );
  }
}
