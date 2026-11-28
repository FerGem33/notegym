import 'package:material_ui/material_ui.dart';

/// Style A palette. See docs/DESIGN.md for usage and contrast ratios.
abstract final class AppColors {
  static const background = Color(0xFF12112A);
  static const surface = Color(0xFF201E45);
  static const surfaceDeep = Color(0xFF0E0D22);

  /// Brand color for large areas and icons. Not for small text.
  static const primary = Color(0xFF6C63FF);

  /// Filled buttons and cards that contain small text.
  static const primaryAction = Color(0xFF5B52E8);
  static const accent = Color(0xFFFFB547);
  static const onAccent = Color(0xFF2A1B00);
  static const textPrimary = Color(0xFFF4F3FF);
  static const textSecondary = Color(0xFFA9A6D0);
  static const staffLine = Color(0xFFE9E7FF);
  static const blackKey = Color(0xFF16152E);
  static const outlineSubtle = Color(0xFF3A376B);
  static const outline = Color(0xFF7A76B8);
  static const success = Color(0xFF4ADE80);
  static const error = Color(0xFFFF7A85);
}
