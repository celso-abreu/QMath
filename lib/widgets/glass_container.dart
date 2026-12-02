import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_pressable.dart';

/// A performant, adaptive frosted-glass surface.
///
/// Blur is clipped to the card instead of applied to the whole screen. Set
/// [blur] to zero for lightweight list items and dense grids.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = AppTheme.radiusLarge,
    this.blur = 18,
    this.opacity,
    this.color,
    this.gradient,
    this.borderColor,
    this.borderWidth = 1,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.shadows,
    this.width,
    this.height,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final double? opacity;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final List<BoxShadow>? shadows;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final baseColor = color ?? context.cardSurface;
    final effectiveOpacity = opacity ?? (context.isDarkTheme ? 0.68 : 0.76);
    final backgroundColor = baseColor.withAlpha(
      (255 * effectiveOpacity).round().clamp(0, 255).toInt(),
    );

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? backgroundColor : null,
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(
          color:
              borderColor ??
              (context.isDarkTheme
                  ? Colors.white.withAlpha(42)
                  : Colors.white.withAlpha(220)),
          width: borderWidth,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: blur > 0
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withAlpha(context.isDarkTheme ? 12 : 22),
                    Colors.white.withAlpha(context.isDarkTheme ? 2 : 5),
                  ],
                )
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: radius,
            child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
          ),
        ),
      ),
    );

    if (blur > 0) {
      surface = BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: surface,
      );
    }

    surface = ClipRRect(borderRadius: radius, child: surface);

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      enabled: onTap != null,
      child: AppPressable(
        enabled: onTap != null,
        pressedScale: 0.985,
        child: Container(
          width: width,
          height: height,
          margin: margin,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow:
                shadows ??
                const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
          ),
          child: surface,
        ),
      ),
    );
  }
}
