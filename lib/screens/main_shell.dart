import 'package:material_ui/material_ui.dart';

import '../models/game_mode.dart';
import '../services/progress_store.dart';
import '../widgets/app_tab_bar.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.progress,
    required this.onStart,
  });

  final PlayerProgress progress;
  final void Function(GameMode mode, bool practice) onStart;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white, Colors.white, Colors.white.withAlpha(0)],
        stops: const [0, 0.88, 1],
      ).createShader(bounds),
      child: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(progress: widget.progress, onStart: widget.onStart),
          ProfileScreen(progress: widget.progress),
        ],
      ),
    ),
    bottomNavigationBar: AppTabBar(
      currentIndex: _currentIndex,
      onChanged: _selectTab,
    ),
  );
}
