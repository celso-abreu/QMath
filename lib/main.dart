import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'models/game_mode.dart';
import 'models/game_result.dart';
import 'screens/game_screen.dart';
import 'screens/main_shell.dart';
import 'screens/result_screen.dart';
import 'services/progress_store.dart';
import 'theme/app_theme.dart';
import 'widgets/app_background.dart';
import 'widgets/app_controls.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );
  runApp(
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      child: const QMathApp(),
    ),
  );
}

class QMathApp extends StatefulWidget {
  const QMathApp({super.key});

  @override
  State<QMathApp> createState() => _QMathAppState();
}

class _QMathAppState extends State<QMathApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  PlayerProgress _progress = const PlayerProgress();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    var saved = const PlayerProgress();
    try {
      saved = await ProgressStore.load();
    } catch (_) {
      // A missing or unavailable local store must never prevent app startup.
    }
    if (!mounted) return;
    setState(() {
      _progress = saved;
      _loading = false;
    });
  }

  Future<void> _startGame(GameMode mode, bool practice) async {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    final result = await navigator.push<GameResult>(
      AppPageRoute<GameResult>(
        page: GameScreen(mode: mode, isPractice: practice),
      ),
    );
    if (result == null || !mounted) return;

    final previous = _progress;
    final updated = await ProgressStore.record(result);
    if (!mounted) return;
    final isNewRecord =
        !result.isPractice &&
        (result.score > (previous.bestScore[result.mode.key] ?? 0) ||
            result.correct > (previous.bestCorrect[result.mode.key] ?? 0));
    setState(() => _progress = updated);

    await navigator.push<void>(
      AppPageRoute<void>(
        page: Builder(
          builder: (resultContext) => ResultScreen(
            result: result,
            isNewRecord: isNewRecord,
            onHome: () => Navigator.of(resultContext).pop(),
            onRetry: () {
              Navigator.of(resultContext).pop();
              Future<void>.delayed(
                Duration.zero,
                () => _startGame(mode, practice),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: _navigatorKey,
    title: 'QMath',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ThemeMode.system,
    home: _loading
        ? const _LoadingScreen()
        : MainShell(progress: _progress, onStart: _startGame),
  );
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: AppBackground(
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLogo(size: 68, showWordmark: false),
              const SizedBox(height: 20),
              Text('QMath', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Preparando sua arena…',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
              ),
              const SizedBox(height: 24),
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
