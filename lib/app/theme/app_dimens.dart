/// Spacing scale (multiples of 4).
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  static const screenMargin = xl;
}

abstract final class AppRadius {
  static const card = 16.0;
  static const field = 16.0;
  static const button = 14.0;
}

abstract final class AppSizes {
  static const minTouchTarget = 48.0;
  static const buttonHeight = 52.0;
  static const largeIcon = 48.0;

  /// Keeps content readable in landscape and on wide screens.
  static const maxContentWidth = 560.0;
}
