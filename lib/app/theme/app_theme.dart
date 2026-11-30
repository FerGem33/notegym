import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The app is dark only.
abstract final class AppTheme {
  static const fontFamily = 'Inter';

  static const systemOverlay = SystemUiOverlayStyle(
    statusBarColor: Color(0x00000000),
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  static const _colorScheme = ColorScheme.dark(
    primary: AppColors.primaryAction,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: AppColors.primaryAction,
    onPrimaryContainer: Color(0xFFFFFFFF),
    secondary: AppColors.accent,
    onSecondary: AppColors.onAccent,
    secondaryContainer: AppColors.accent,
    onSecondaryContainer: AppColors.onAccent,
    surface: AppColors.background,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceContainerLowest: AppColors.surfaceDeep,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surface,
    surfaceContainerHighest: AppColors.surface,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineSubtle,
    error: AppColors.error,
    onError: AppColors.background,
  );

  static TextStyle _text(
    double size,
    FontWeight weight, [
    Color color = AppColors.textPrimary,
  ]) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.3,
  );

  /// Sizes: 40 display, 24 title, 18 section, 16 body and buttons,
  /// 14 secondary, 12 captions.
  static final _textTheme = TextTheme(
    displaySmall: _text(40, FontWeight.w700),
    headlineSmall: _text(24, FontWeight.w700),
    titleLarge: _text(24, FontWeight.w700),
    titleMedium: _text(18, FontWeight.w600),
    titleSmall: _text(16, FontWeight.w600),
    bodyLarge: _text(16, FontWeight.w400),
    bodyMedium: _text(14, FontWeight.w400),
    bodySmall: _text(12, FontWeight.w400, AppColors.textSecondary),
    labelLarge: _text(16, FontWeight.w600),
    labelMedium: _text(12, FontWeight.w600),
    labelSmall: _text(12, FontWeight.w600),
  );

  static OutlineInputBorder _fieldBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: color, width: width),
      );

  static ThemeData dark() {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
    );
    const buttonMinSize = Size(AppSizes.minTouchTarget, AppSizes.buttonHeight);

    return ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      fontFamily: fontFamily,
      textTheme: _textTheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: const Color(0x00000000),
        scrolledUnderElevation: 0,
        systemOverlayStyle: systemOverlay,
        titleTextStyle: _textTheme.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.outlineSubtle),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryAction,
          foregroundColor: const Color(0xFFFFFFFF),
          disabledBackgroundColor: AppColors.surface,
          disabledForegroundColor: AppColors.textSecondary,
          minimumSize: buttonMinSize,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          textStyle: _textTheme.labelLarge,
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          minimumSize: const Size.square(AppSizes.minTouchTarget),
          textStyle: _textTheme.labelLarge,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.accent,
          side: const BorderSide(color: AppColors.outline),
          minimumSize: const Size.square(AppSizes.minTouchTarget),
          textStyle: _textTheme.labelLarge,
          shape: buttonShape,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          selectedForegroundColor: AppColors.onAccent,
          selectedBackgroundColor: AppColors.accent,
          side: const BorderSide(color: AppColors.outline),
          minimumSize: const Size.square(AppSizes.minTouchTarget),
          textStyle: _textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        hintStyle: _textTheme.bodyLarge?.copyWith(
          color: AppColors.textSecondary,
        ),
        errorStyle: _textTheme.bodyMedium?.copyWith(color: AppColors.error),
        errorMaxLines: 3,
        enabledBorder: _fieldBorder(AppColors.outline),
        disabledBorder: _fieldBorder(AppColors.outlineSubtle),
        focusedBorder: _fieldBorder(AppColors.accent, 2),
        errorBorder: _fieldBorder(AppColors.error),
        focusedErrorBorder: _fieldBorder(AppColors.error, 2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: const Color(0x00000000),
        indicatorColor: AppColors.surface,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.accent
                : AppColors.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => _textTheme.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? AppColors.accent
                : AppColors.textSecondary,
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accent,
        linearTrackColor: AppColors.outlineSubtle,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surface,
        contentTextStyle: _textTheme.bodyMedium,
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.outlineSubtle),
    );
  }
}
