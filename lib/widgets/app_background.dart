import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Shared canvas with soft colour fields that make nearby glass visible.
/// The background is static and repaint-isolated to keep scrolling smooth.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkTheme;
    final overlayStyle = isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
      child: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: IgnorePointer(
                child: Stack(
                  children: [
                    Positioned(
                      top: -110,
                      right: -100,
                      child: _ColourField(
                        size: 300,
                        colors: isDark
                            ? const [Color(0x33007AFF), Color(0x00007AFF)]
                            : const [Color(0x36007AFF), Color(0x00007AFF)],
                      ),
                    ),
                    Positioned(
                      top: 280,
                      left: -160,
                      child: _ColourField(
                        size: 340,
                        colors: isDark
                            ? const [Color(0x257C5CFC), Color(0x007C5CFC)]
                            : const [Color(0x247C5CFC), Color(0x007C5CFC)],
                      ),
                    ),
                    Positioned(
                      bottom: -130,
                      right: -90,
                      child: _ColourField(
                        size: 280,
                        colors: isDark
                            ? const [Color(0x1F64D2FF), Color(0x0064D2FF)]
                            : const [Color(0x1F64D2FF), Color(0x0064D2FF)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _ColourField extends StatelessWidget {
  const _ColourField({required this.size, required this.colors});

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: colors),
    ),
  );
}
