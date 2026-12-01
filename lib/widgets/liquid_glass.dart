import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A Flutter approximation of Apple's Liquid Glass for a floating control.
///
/// The native material also provides system-driven reflection, refraction and
/// accessibility behaviour. This widget combines backdrop magnification,
/// blur, reflected colour and a specular rim without claiming native parity.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.width,
    required this.height,
    required this.child,
    this.borderRadius = 32,
    this.blur = 20,
    this.magnification = 1.035,
  });

  final double width;
  final double height;
  final Widget child;
  final double borderRadius;
  final double blur;
  final double magnification;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkTheme;
    final highContrast = MediaQuery.of(context).highContrast;
    final magnification = highContrast ? 1.0 : this.magnification;
    final blurFilter = ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur);
    final filter = magnification == 1.0
        ? blurFilter
        : ui.ImageFilter.compose(
            outer: blurFilter,
            inner: ui.ImageFilter.matrix(
              _magnificationMatrix(width, height, magnification),
              filterQuality: ui.FilterQuality.medium,
            ),
          );
    final opacityScale = highContrast ? 1.45 : 1.0;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 100 : 24),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.white.withAlpha(isDark ? 8 : 80),
            blurRadius: 2,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: filter,
          child: CustomPaint(
            foregroundPainter: _SpecularRimPainter(
              borderRadius: borderRadius,
              isDark: isDark,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              const Color(0xFF45454D).withAlpha(
                                _alpha(104, opacityScale),
                              ),
                              const Color(0xFF1C1C1E).withAlpha(
                                _alpha(82, opacityScale),
                              ),
                              const Color(0xFF28313D).withAlpha(
                                _alpha(96, opacityScale),
                              ),
                            ]
                          : [
                              Colors.white.withAlpha(_alpha(142, opacityScale)),
                              Colors.white.withAlpha(_alpha(96, opacityScale)),
                              const Color(0xFFE4F2FF).withAlpha(
                                _alpha(112, opacityScale),
                              ),
                            ],
                      stops: const [0, 0.52, 1],
                    ),
                  ),
                ),
                Positioned(
                  top: -58,
                  left: -24,
                  child: IgnorePointer(
                    child: Container(
                      width: width * 0.82,
                      height: 104,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withAlpha(isDark ? 32 : 68),
                            Colors.white.withAlpha(0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

int _alpha(int value, double scale) =>
    (value * scale).round().clamp(0, 255).toInt();

Float64List _magnificationMatrix(
  double width,
  double height,
  double scale,
) {
  final dx = (1 - scale) * width / 2;
  final dy = (1 - scale) * height / 2;
  return Float64List.fromList([
    scale, 0, 0, 0, //
    0, scale, 0, 0, //
    0, 0, 1, 0, //
    dx, dy, 0, 1,
  ]);
}

class _SpecularRimPainter extends CustomPainter {
  const _SpecularRimPainter({
    required this.borderRadius,
    required this.isDark,
  });

  final double borderRadius;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withAlpha(isDark ? 170 : 240),
          Colors.white.withAlpha(isDark ? 30 : 90),
          const Color(0xFF8DD8FF).withAlpha(isDark ? 80 : 100),
          Colors.white.withAlpha(isDark ? 105 : 190),
        ],
        stops: const [0, 0.43, 0.72, 1],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(0.7),
        Radius.circular(borderRadius - 0.7),
      ),
      rim,
    );

    final innerLight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withAlpha(isDark ? 24 : 52),
          Colors.white.withAlpha(0),
        ],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(2),
        Radius.circular(borderRadius - 2),
      ),
      innerLight,
    );
  }

  @override
  bool shouldRepaint(_SpecularRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius || oldDelegate.isDark != isDark;
}
