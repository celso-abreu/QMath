import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../models/game_mode.dart';
import '../services/auth_service.dart';
import '../services/progress_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_tab_bar.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'ranking_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.progress,
    required this.onStart,
    this.authService,
  });

  final PlayerProgress progress;
  final void Function(GameMode mode, bool practice) onStart;
  final AuthService? authService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        progress: widget.progress,
        onStart: widget.onStart,
        onOpenProgress: () => _selectTab(2),
      ),
      RankingScreen(
        progress: widget.progress,
        onPlay: () => _selectTab(0),
      ),
      ProfileScreen(progress: widget.progress, authService: widget.authService),
    ];

    return GlassScaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      statusBarStyle: GlassStatusBarStyle.none,
      extendBody: true,
      body: AnimatedSwitcher(
        duration: context.motion(const Duration(milliseconds: 220)),
        reverseDuration: context.motion(const Duration(milliseconds: 140)),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: KeyedSubtree(
          key: ValueKey('shell-page-$_currentIndex'),
          child: pages[_currentIndex],
        ),
      ),
      bottomBar: AppTabBar(
        currentIndex: _currentIndex,
        onChanged: _selectTab,
      ),
    );
  }
}
