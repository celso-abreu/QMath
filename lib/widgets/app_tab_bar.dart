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

    return GlassTabBar.bottom(
      tabs: [
        GlassTab(
          label: 'Início',
          semanticLabel: 'Início',
          icon: const Icon(Icons.home_rounded),
          activeIcon: const Icon(Icons.home_rounded),
          glowColor: AppTheme.primary,
        ),
        GlassTab(
          label: 'Progresso',
          semanticLabel: 'Progresso',
          icon: const Icon(Icons.insights_rounded),
          activeIcon: const Icon(Icons.insights_rounded),
          glowColor: AppTheme.primary,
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
      tabWidth: 126,
      iconLabelSpacing: 2,
      iconSize: 21,
      labelFontSize: 11,
      textStyle: Theme.of(context).textTheme.labelSmall?.copyWith(height: 1.1),
      indicatorBorderRadius: 25,
      indicatorColor: AppTheme.primary.withAlpha(isDark ? 42 : 28),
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
      interactionGlowColor: AppTheme.primary,
    );
  }
}
