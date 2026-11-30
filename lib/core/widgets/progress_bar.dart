import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/app/theme/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// A bar that glides to its new value. Screen readers skip it, so say the
/// same in text next to it.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.height = 8});

  /// From 0 to 1.
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      // With no begin, only later changes move.
      tween: Tween(end: value),
      duration: AppMotion.of(context, AppMotion.slow),
      curve: Curves.easeOut,
      builder: (context, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: height,
        borderRadius: BorderRadius.circular(AppSpacing.xs),
      ),
    ),
  );
}
