import 'package:material_ui/material_ui.dart';

/// Animation lengths. Every animation takes its duration through [of], so all
/// of them stop when the system asks to reduce motion.
abstract final class AppMotion {
  static const quick = Duration(milliseconds: 150);
  static const standard = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 300);

  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
