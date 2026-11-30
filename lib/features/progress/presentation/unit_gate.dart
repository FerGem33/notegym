import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/features/profile/presentation/profile_providers.dart';
import 'package:final_proyect/features/progress/domain/lesson_path.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/lesson_path_provider.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:final_proyect/features/progress/presentation/unit_labels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Wraps a unit's routes, so a locked unit can't be opened by any way in.
///
/// Once open, it stays open: a change in the stored progress never takes the
/// screen away in the middle of a round.
class UnitGate extends ConsumerStatefulWidget {
  const UnitGate({super.key, required this.unit, required this.child});

  final UnitId unit;
  final Widget child;

  @override
  ConsumerState<UnitGate> createState() => _UnitGateState();
}

class _UnitGateState extends ConsumerState<UnitGate> {
  bool _admitted = false;

  @override
  Widget build(BuildContext context) {
    // The first unit needs no progress, so it never waits for it.
    _admitted = _admitted || LessonPath.requiredFor(widget.unit) == null;
    if (_admitted) return widget.child;

    final path = ref.watch(lessonPathProvider);
    if (path != null && path.isUnlocked(widget.unit)) {
      _admitted = true;
      return widget.child;
    }

    final l10n = context.l10n;
    final user = ref.watch(userProgressProvider);
    final Widget content;
    if (path == null) {
      content = const LoadingView();
    } else if (user.hasError || user.value == null) {
      // Locked only because the progress is unknown.
      content = ErrorView(
        title: l10n.progressErrorTitle,
        message: l10n.lockedUnknownMessage,
        onRetry: () => ref
          ..invalidate(profileSyncProvider)
          ..invalidate(userProgressProvider),
      );
    } else {
      content = EmptyView(
        title: l10n.lockedTitle,
        message: l10n.lockedMessage(
          l10n.unitName(LessonPath.requiredFor(widget.unit)!),
        ),
        icon: Icons.lock_outline,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.unitName(widget.unit))),
      body: ScreenBody(
        centered: true,
        children: [
          content,
          TextButton(
            onPressed: () => context.go(Routes.learn),
            child: Text(l10n.backToLearn),
          ),
        ],
      ),
    );
  }
}
