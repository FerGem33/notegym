import 'package:final_proyect/app/theme/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Fades and grows [child] in when it's first shown. Screen readers get the
/// child from the first frame.
class Appear extends StatelessWidget {
  const Appear({
    super.key,
    required this.child,
    this.duration = AppMotion.standard,
    this.from = 0.95,
  });

  final Widget child;
  final Duration duration;

  /// The starting scale.
  final double from;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: AppMotion.of(context, duration),
    curve: Curves.easeOutCubic,
    child: child,
    builder: (context, value, child) => Opacity(
      opacity: value,
      alwaysIncludeSemantics: true,
      child: Transform.scale(scale: from + (1 - from) * value, child: child),
    ),
  );
}
