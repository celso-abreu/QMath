import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Visual tokens inspired by Apple's Human Interface Guidelines.
///
/// The app intentionally keeps the native platform font: San Francisco on
/// iOS and Roboto on Android. This avoids a runtime font download while still
/// giving every platform a familiar, highly legible experience.
abstract final class AppTheme {
  static const primary = Color(0xFF007AFF);
  static const primaryDark = Color(0xFF0062CC);
  static const purple = Color(0xFF7C5CFC);
  static const cyan = Color(0xFF64D2FF);
  static const ink = Color(0xFF1D1D1F);
  static const muted = Color(0xFF6E6E73);
  static const canvas = Color(0xFFF5F5F7);
  static const line = Color(0x14000000);
  static const green = Color(0xFF248A3D);
  static const greenBright = Color(0xFF34C759);
  static const red = Color(0xFFD70015);
  static const redBright = Color(0xFFFF3B30);
  static const orange = Color(0xFFFF9500);

  static const darkCanvas = Color(0xFF09090B);
  static const darkSurface = Color(0xFF1C1C1E);
  static const darkInk = Color(0xFFF5F5F7);
  static const darkMuted = Color(0xFFA1A1A6);
  static const darkLine = Color(0x24FFFFFF);

  static const pagePadding = EdgeInsets.symmetric(horizontal: 20);
  static const radiusSmall = 14.0;
  static const radiusMedium = 20.0;
  static const radiusLarge = 28.0;

  static ThemeData get light => _theme(Brightness.light);
  static ThemeData get dark => _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: Colors.white,
      secondary: purple,
      onSecondary: Colors.white,
      error: isDark ? redBright : red,
      onError: Colors.white,
      surface: isDark ? darkSurface : Colors.white,
      onSurface: isDark ? darkInk : ink,
      surfaceContainerHighest: isDark
          ? const Color(0xFF2C2C2E)
          : const Color(0xFFE9E9EE),
      onSurfaceVariant: isDark ? darkMuted : muted,
      outline: isDark ? darkLine : line,
      outlineVariant: isDark ? const Color(0x16FFFFFF) : const Color(0x0D000000),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: isDark ? Colors.white : ink,
      onInverseSurface: isDark ? ink : Colors.white,
      inversePrimary: isDark ? cyan : primaryDark,
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? darkCanvas : canvas,
      canvasColor: isDark ? darkCanvas : canvas,
      dividerColor: scheme.outline,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      textTheme: _textTheme(scheme.onSurface),
      iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: Color(0x14007AFF),
        circularTrackColor: Color(0x14007AFF),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outline,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        modalBarrierColor: Color(0x66000000),
        showDragHandle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? Colors.white : ink,
        contentTextStyle: TextStyle(
          color: isDark ? ink : Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.all(16),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: Color(0x33007AFF),
        selectionHandleColor: primary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 54),
          backgroundColor: primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: scheme.surfaceContainerHighest,
          disabledForegroundColor: scheme.onSurfaceVariant,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 54),
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: isDark ? const Color(0xFF53ACFF) : primaryDark,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  static TextTheme _textTheme(Color color) => TextTheme(
    displaySmall: TextStyle(
      color: color,
      fontSize: 40,
      height: 1.08,
      fontWeight: FontWeight.w700,
      letterSpacing: -1.2,
    ),
    headlineLarge: TextStyle(
      color: color,
      fontSize: 34,
      height: 1.12,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.9,
    ),
    headlineMedium: TextStyle(
      color: color,
      fontSize: 28,
      height: 1.16,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.7,
    ),
    headlineSmall: TextStyle(
      color: color,
      fontSize: 24,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    titleLarge: TextStyle(
      color: color,
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.35,
    ),
    titleMedium: TextStyle(
      color: color,
      fontSize: 17,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
    ),
    titleSmall: TextStyle(
      color: color,
      fontSize: 15,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(color: color, fontSize: 16, height: 1.45),
    bodyMedium: TextStyle(color: color, fontSize: 14, height: 1.45),
    bodySmall: TextStyle(color: color, fontSize: 12, height: 1.4),
    labelLarge: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600),
    labelSmall: TextStyle(
      color: color,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
    ),
  );
}

extension QMathThemeContext on BuildContext {
  bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;
  Color get textPrimary => Theme.of(this).colorScheme.onSurface;
  Color get textSecondary => isDarkTheme ? AppTheme.darkMuted : AppTheme.muted;
  Color get hairline => isDarkTheme ? AppTheme.darkLine : AppTheme.line;
  Color get cardSurface => isDarkTheme ? AppTheme.darkSurface : Colors.white;
  bool get reduceMotion => MediaQuery.maybeOf(this)?.disableAnimations ?? false;
  Duration motion(Duration duration) => reduceMotion ? Duration.zero : duration;

  /// Adjusts accent text to WCAG AA against the current surface while
  /// preserving its hue. Decorative icons can keep the original accent.
  Color readableAccent(Color color) {
    final background = isDarkTheme ? AppTheme.darkCanvas : AppTheme.canvas;
    var adjusted = color;
    for (var attempt = 0; attempt <= 20; attempt += 1) {
      if (colorContrastRatio(adjusted, background) >= 4.5) return adjusted;
      final hsl = HSLColor.fromColor(adjusted);
      final lightness = (hsl.lightness + (isDarkTheme ? 0.055 : -0.055))
          .clamp(0.0, 1.0)
          .toDouble();
      adjusted = hsl.withLightness(lightness).toColor();
    }
    return isDarkTheme ? AppTheme.darkInk : AppTheme.ink;
  }
}

/// WCAG relative-luminance contrast ratio, from 1:1 to 21:1.
double colorContrastRatio(Color first, Color second) {
  final a = _relativeLuminance(first);
  final b = _relativeLuminance(second);
  final lighter = a > b ? a : b;
  final darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}

double _relativeLuminance(Color color) {
  final r = _linearChannel(color.r);
  final g = _linearChannel(color.g);
  final b = _linearChannel(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _linearChannel(double value) => value <= 0.04045
    ? value / 12.92
    : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
