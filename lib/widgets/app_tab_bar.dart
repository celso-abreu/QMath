import 'dart:async';
import 'dart:math' as math;

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:liquid_glass_widgets/theme/glass_theme_helpers.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class AppTabBar extends StatefulWidget {
  const AppTabBar({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  State<AppTabBar> createState() => _AppTabBarState();
}

class _AppTabBarState extends State<AppTabBar> {
  Timer? _restingLensTimer;
  bool _interacting = false;

  void _beginInteraction(PointerDownEvent event) {
    _restingLensTimer?.cancel();
    if (_interacting) return;
    setState(() => _interacting = true);
  }

  void _endInteraction(PointerEvent event) {
    _restingLensTimer?.cancel();
    // GlassTabBar fades its transient lens over 300 ms. Keep that lens in
    // charge until the hand-off, then reveal the identical persistent lens.
    _restingLensTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _interacting = false);
    });
  }

  @override
  void dispose() {
    _restingLensTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkTheme;
    final selectedColor = isDark ? AppTheme.cyan : AppTheme.primaryDark;
    final unselectedColor = context.textSecondary;
    final platter = isDark
        ? LiquidGlassSettings.ios27Dark
        : LiquidGlassSettings.ios27Light;
    final indicatorSettings = AnimatedGlassIndicator.baseIndicatorSettings
        .copyWith(
          refractiveIndex: 1.14,
          lightIntensity: 0.18,
          ambientRim: 0.14,
          rimLight: 0.65,
        );
    const indicatorExpansion = EdgeInsets.symmetric(
      horizontal: 6,
      vertical: 7,
    );
    final selectionSpring = GlassSpring.smooth(
      duration: const Duration(milliseconds: 280),
    );
    const tabCount = 3;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final barWidth = math.min(330.0, math.max(0.0, screenWidth - 32));

    return Listener(
      behavior: HitTestBehavior.deferToChild,
      onPointerDown: _beginInteraction,
      onPointerUp: _endInteraction,
      onPointerCancel: _endInteraction,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: math.max(16.0, (screenWidth - barWidth) / 2),
          vertical: 12,
        ),
        child: SizedBox(
          width: barWidth,
          height: 64,
          child: VelocitySpringBuilder(
            value: -1.0 + (2.0 * widget.currentIndex / (tabCount - 1)),
            active: false,
            springWhenActive: GlassSpring.interactive(),
            springWhenReleased: selectionSpring,
            builder: (context, alignment, velocity, _) => Stack(
              children: [
                // The inline constructor exposes the snap spring and uses the
                // same TabBarBottomLayout engine as .bottom in 1.23.0.
                GlassTabBar.inline(
                  tabs: const [
                    GlassTab(
                      label: 'Início',
                      semanticLabel: 'Início',
                      icon: Icon(Icons.home_rounded),
                      activeIcon: Icon(Icons.home_rounded),
                    ),
                    GlassTab(
                      label: 'Ranking',
                      semanticLabel: 'Ranking',
                      icon: Icon(Icons.leaderboard_rounded),
                      activeIcon: Icon(Icons.leaderboard_rounded),
                    ),
                    GlassTab(
                      label: 'Progresso',
                      semanticLabel: 'Progresso',
                      icon: Icon(Icons.insights_rounded),
                      activeIcon: Icon(Icons.insights_rounded),
                    ),
                  ],
                  selectedIndex: widget.currentIndex,
                  onTabSelected: widget.onChanged,
                  horizontalPadding: 0,
                  verticalPadding: 0,
                  barHeight: 64,
                  barBorderRadius: 32,
                  tabPadding: const EdgeInsets.symmetric(horizontal: 4),
                  spacing: 8,
                  tabWidth: barWidth / tabCount,
                  iconLabelSpacing: 2,
                  iconSize: 21,
                  labelFontSize: 11,
                  textStyle: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(height: 1.1),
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
                  indicatorExpansion: indicatorExpansion,
                  // The persistent lens owns the resting optics. The package
                  // indicator owns touch/drag optics, without an opaque pill.
                  indicatorColor: Colors.transparent,
                  indicatorSettings: indicatorSettings,
                  innerBlur: 0,
                  indicatorPinchStrength: 0.2,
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
                  springDescription: selectionSpring,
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
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      // AnimatedGlassIndicator returns Positioned and must be
                      // a direct Stack child, like the library's own host.
                      child: Stack(
                        children: [
                          AnimatedGlassIndicator(
                            key: const ValueKey('persistent-selection-lens'),
                            velocity: velocity,
                            itemCount: tabCount,
                            alignment: Alignment(alignment, 0),
                            // Unlike the host indicator, this optical lens
                            // never disappears at rest. It is hidden only
                            // while the host handles a pointer, preventing
                            // double glass passes.
                            thickness: _interacting ? 0 : 1,
                            quality: GlassThemeHelpers.resolveQuality(
                              context,
                              fallback: GlassQuality.premium,
                            ),
                            indicatorColor: Colors.transparent,
                            isBackgroundIndicator: false,
                            paintBackground: false,
                            paintGlass: true,
                            padding: const EdgeInsets.all(4),
                            expansion: indicatorExpansion,
                            settings: indicatorSettings,
                            borderRadius: 25,
                            pinchStrength: 0.2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
