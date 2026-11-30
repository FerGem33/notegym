import 'package:flutter/services.dart';

/// The app's vibrations. All are light, and Android skips them when touch
/// feedback is turned off on the phone.
abstract final class AppHaptics {
  /// A piano key went down.
  static void keyPress() => HapticFeedback.lightImpact();

  /// A tap picked the right answer. In note reading the key press already
  /// vibrates, so only [wrongAnswer] is added there.
  static void rightAnswer() => HapticFeedback.selectionClick();

  static void wrongAnswer() => HapticFeedback.mediumImpact();

  /// The results of a passed round or a completed challenge appeared.
  static void roundPassed() => HapticFeedback.mediumImpact();
}
