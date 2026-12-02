import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'app_pressable.dart';

enum AppButtonVariant { primary, secondary, glass }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.expand = true,
    this.semanticLabel,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool expand;
  final String? semanticLabel;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final visuallyEnabled = onPressed != null || isLoading;
    final isPrimary = variant == AppButtonVariant.primary;
    final isGlass = variant == AppButtonVariant.glass;
    final foreground = !visuallyEnabled
        ? context.textSecondary
        : isPrimary || isGlass
        ? Colors.white
        : context.textPrimary;

    final decoration = BoxDecoration(
      gradient: visuallyEnabled && isPrimary
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF006EDC), AppTheme.primaryDark],
            )
          : null,
      color: isPrimary
          ? visuallyEnabled
                ? AppTheme.primaryDark
                : Theme.of(context).colorScheme.surfaceContainerHighest
          : isGlass
          ? Colors.white.withAlpha(visuallyEnabled ? 36 : 18)
          : context.cardSurface.withAlpha(context.isDarkTheme ? 150 : 220),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: isGlass
            ? Colors.white.withAlpha(65)
            : isPrimary
            ? Colors.transparent
            : context.hairline,
      ),
      boxShadow: visuallyEnabled && isPrimary
          ? const [
              BoxShadow(
                color: Color(0x33007AFF),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ]
          : null,
    );

    final button = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onPressed!();
              }
            : null,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading) ...[
                SizedBox(
                  width: 19,
                  height: 19,
                  child: context.reduceMotion
                      ? Icon(Icons.hourglass_top_rounded, size: 19, color: foreground)
                      : CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: foreground,
                        ),
                ),
                const SizedBox(width: 9),
              ] else if (icon != null) ...[
                Icon(icon, size: 20, color: foreground),
                const SizedBox(width: 9),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: MediaQuery.textScalerOf(context).scale(1.0) > 1.3 ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      label: semanticLabel,
      button: true,
      enabled: enabled,
      child: AppPressable(
        enabled: enabled,
        child: Container(
          width: expand ? double.infinity : null,
          constraints: const BoxConstraints(minHeight: 56),
          decoration: decoration,
          child: button,
        ),
      ),
    );
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.foregroundColor,
    this.size = 48,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? foregroundColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final isDark = context.isDarkTheme;
    final glass = isDark
        ? LiquidGlassSettings.ios27Dark
        : LiquidGlassSettings.ios27Light;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: Center(
        child: Tooltip(
      message: tooltip,
      child: GlassButton(
        icon: Icon(icon),
        label: tooltip,
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onPressed!();
              }
            : () {},
        enabled: enabled,
        width: size,
        height: size,
        iconSize: 22,
        iconColor: enabled
            ? foregroundColor ?? context.textPrimary
            : context.textSecondary.withAlpha(100),
        shape: LiquidRoundedRectangle(borderRadius: size * 0.34),
        useOwnLayer: true,
        settings: glass.copyWith(
          glassColor: Color(isDark ? 0x14FFFFFF : 0x30FFFFFF),
          sizeAdaptive: false,
          thickness: 26,
          blur: 3,
          frost: 2,
          frostOpacity: 0.25,
          refractiveIndex: 1.25,
          lightIntensity: isDark ? 0.22 : 0.3,
          ambientStrength: 0.1,
          fresnelStrength: 0.5,
          rimLight: isDark ? 0.5 : 0.9,
          rimShade: 0.35,
          standardOpacityMultiplier: 0.85,
        ),
        interactionScale: 1.04,
        stretch: 0.12,
        glowColor: Colors.transparent,
        glowRadius: 0,
      ),
        ),
      ),
    );
  }
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 44, this.showWordmark = true});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF39A0FF), AppTheme.primary, AppTheme.purple],
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33007AFF),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'Q',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.52,
          height: 1,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
        ),
      ),
    );

    if (!showWordmark) {
      return Semantics(label: 'QMath', image: true, child: mark);
    }

    return Semantics(
      label: 'QMath, sua arena matemática',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'QMath',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 21,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'SUA ARENA MATEMÁTICA',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.05,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            if (subtitle != null) ...[
              const SizedBox(height: 5),
              Text(
                subtitle!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
              ),
            ],
          ],
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 12), trailing!],
    ],
  );
}

class AppIconBadge extends StatelessWidget {
  const AppIconBadge({
    super.key,
    this.icon,
    this.label,
    this.color = AppTheme.primary,
    this.size = 42,
    this.muted = false,
    this.onDark = false,
  }) : assert(icon != null || label != null);

  final IconData? icon;
  final String? label;
  final Color color;
  final double size;
  final bool muted;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final foreground = muted
        ? context.textSecondary
        : onDark
        ? Colors.white
        : color;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: onDark
              ? [Colors.white.withAlpha(42), Colors.white.withAlpha(16)]
              : [
                  color.withAlpha(muted ? 10 : 28),
                  color.withAlpha(muted ? 5 : 12),
                ],
        ),
        borderRadius: BorderRadius.circular(size * 0.31),
        border: Border.all(
          color: onDark
              ? Colors.white.withAlpha(42)
              : color.withAlpha(muted ? 12 : 28),
        ),
      ),
      child: label != null
          ? Text(
              label!,
              maxLines: 1,
              style: TextStyle(
                color: foreground,
                fontSize: size * 0.42,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            )
          : Icon(icon, color: foreground, size: size * 0.48),
    );
  }
}

class AppPill extends StatelessWidget {
  const AppPill({
    super.key,
    required this.label,
    this.icon,
    this.color = AppTheme.primary,
    this.onDark = false,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final foreground = onDark || context.isDarkTheme
        ? Colors.white
        : context.readableAccent(color);
    return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: onDark ? Colors.white.withAlpha(28) : color.withAlpha(20),
      borderRadius: BorderRadius.circular(100),
      border: Border.all(
        color: onDark ? Colors.white.withAlpha(38) : color.withAlpha(28),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: foreground),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: foreground,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ],
    ),
    );
  }
}

class AppReveal extends StatelessWidget {
  const AppReveal({super.key, required this.child, this.delay = 0});

  final Widget child;
  final int delay;

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return child;
    final totalDuration = 430 + delay;
    final intervalStart = totalDuration == 0 ? 0.0 : delay / totalDuration;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalDuration),
      curve: Interval(intervalStart, 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class AppPageRoute<T> extends PageRouteBuilder<T> {
  static const reverseDuration = Duration(milliseconds: 220);

  AppPageRoute({required Widget page, super.settings})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: reverseDuration,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          if (context.reduceMotion) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      );
}
