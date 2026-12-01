import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'glass_container.dart';

class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: Center(
      heightFactor: 1,
      child: GlassContainer(
        width: 252,
        borderRadius: 28,
        blur: 28,
        opacity: context.isDarkTheme ? 0.62 : 0.68,
        shadows: [
          BoxShadow(
            color: context.isDarkTheme
                ? Colors.black.withAlpha(90)
                : Colors.black.withAlpha(24),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
        padding: const EdgeInsets.all(5),
        child: SizedBox(
          height: 54,
          child: Row(
            children: [
              Expanded(
                child: _TabItem(
                  label: 'Início',
                  icon: Icons.home_rounded,
                  selected: currentIndex == 0,
                  onTap: () => onChanged(0),
                ),
              ),
              Expanded(
                child: _TabItem(
                  label: 'Progresso',
                  icon: Icons.insights_rounded,
                  selected: currentIndex == 1,
                  onTap: () => onChanged(1),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? (context.isDarkTheme ? AppTheme.cyan : AppTheme.primaryDark)
        : context.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: AnimatedContainer(
              duration: context.reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: selected
                    ? AppTheme.primary.withAlpha(context.isDarkTheme ? 52 : 32)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 21, color: foreground),
                  const SizedBox(height: 2),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 11,
                        height: 1.1,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
