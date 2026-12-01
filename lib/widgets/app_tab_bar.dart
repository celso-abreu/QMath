import 'dart:math' as math;

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkTheme;
    final selectedColor = isDark ? AppTheme.cyan : AppTheme.primaryDark;
    final unselectedColor = context.textSecondary;
    final platter = isDark
        ? LiquidGlassSettings.ios27Dark
        : LiquidGlassSettings.ios27Light;

    // The inline constructor exposes the snap spring and uses the same
    // TabBarBottomLayout engine as .bottom in liquid_glass_widgets 1.23.0.
    // GlassScaffold still owns its floating bottom placement and safe area.
    return GlassTabBar.inline(
      tabs: const [
        GlassTab(
          label: 'Início',
          semanticLabel: 'Início',
          icon: Icon(Icons.home_rounded),
          activeIcon: Icon(Icons.home_rounded),
        ),
        GlassTab(
          label: 'Progresso',
          semanticLabel: 'Progresso',
          icon: Icon(Icons.insights_rounded),
          activeIcon: Icon(Icons.insights_rounded),
        ),
      ],
      selectedIndex: currentIndex,
      onTabSelected: onChanged,
      horizontalPadding: math.max(
        21.0,
        (MediaQuery.sizeOf(context).width - 252) / 2,
      ),
      verticalPadding: 12,
      barHeight: 64,
      barBorderRadius: 32,
      tabPadding: const EdgeInsets.symmetric(horizontal: 4),
      spacing: 8,
      tabWidth: 126,
      iconLabelSpacing: 2,
      iconSize: 21,
      labelFontSize: 11,
      textStyle: Theme.of(context).textTheme.labelSmall?.copyWith(height: 1.1),
      // Keep the platter visibly refractive at rest instead of relying on the
      // transient lifted lens to communicate that this is a glass surface.
      settings: platter.copyWith(
        glassColor: Color(isDark ? 0x12FFFFFF : 0x38FFFFFF),
        thickness: 34,
        blur: 4,
        frost: 3,
        frostOpacity: 0.3,
        refractiveIndex: 1.3,
        saturation: 1.2,
        lightIntensity: isDark ? 0.22 : 0.28,
        ambientStrength: 0.12,
        fresnelStrength: 0.45,
        rimLight: isDark ? 0.5 : 0.9,
        rimShade: 0.18,
        bodyShade: isDark ? 0.12 : 0,
        standardOpacityMultiplier: 0.78,
      ),
      indicatorBorderRadius: 25,
      indicatorExpansion: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 7,
      ),
      indicatorColor: AppTheme.primary.withAlpha(isDark ? 38 : 24),
      indicatorSettings: AnimatedGlassIndicator.baseIndicatorSettings.copyWith(
        refractiveIndex: 1.14,
        lightIntensity: 0.18,
        ambientRim: 0.14,
        rimLight: 0.65,
      ),
      // The resting blur keeps the selected pill legible and tangible after
      // the package fades its transient interaction lens out.
      innerBlur: 5,
      indicatorPinchStrength: 0.2,
      // Avoid the default 660 ms trailing bounce and the extra native-lens
      // content-warp pass. One critically damped motion is smoother and costs
      // less GPU work while retaining the package's shader-based optics.
      indicatorJelly: const IndicatorJellyPhysics(
        travelStretch: 0.06,
        travelThinning: 0.2,
        travelFlatten: 0,
        trailingDuration: Duration(milliseconds: 320),
        trailingBounce: 0,
        compressionBulge: 0.25,
        maxCompression: 0.12,
        maxDragStretch: 0.05,
      ),
      indicatorLens: IndicatorLensOptics.disabled,
      springDescription: GlassSpring.smooth(
        duration: const Duration(milliseconds: 280),
      ),
      pressScale: 1.015,
      selectedIconColor: selectedColor,
      selectedLabelColor: selectedColor,
      unselectedIconColor: unselectedColor,
      unselectedLabelColor: unselectedColor,
      selectedLabelStyle: const TextStyle(
        fontSize: 11,
        height: 1.1,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 11,
        height: 1.1,
        fontWeight: FontWeight.w600,
      ),
      interactionGlowColor: Colors.transparent,
    );
  }
}
