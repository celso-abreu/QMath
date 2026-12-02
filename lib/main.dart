import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'models/achievement.dart';
import 'models/game_mode.dart';
import 'models/game_result.dart';
import 'screens/game_screen.dart';
import 'screens/main_shell.dart';
import 'screens/result_screen.dart';
import 'services/auth_service.dart';
import 'services/progress_store.dart';
import 'services/supabase_auth_repository.dart';
import 'theme/app_theme.dart';
import 'widgets/app_controls.dart';
import 'widgets/app_skeleton.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  final auth = await _initializeAuth();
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
      child: QMathApp(authService: auth),
    ),
  );
}

Future<AuthService?> _initializeAuth() async {
  try {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
    return AuthService(SupabaseAuthRepository(Supabase.instance.client));
  } on Exception catch (error) {
    // Local play remains available if authentication cannot be initialized.
    debugPrint('QMath authentication unavailable: ${error.runtimeType}');
    return null;
  }
}

class QMathApp extends StatefulWidget {
  const QMathApp({
    super.key,
    this.progressLoader = ProgressStore.load,
    this.authService,
  });

  final Future<PlayerProgress> Function() progressLoader;
  final AuthService? authService;

  @override
  State<QMathApp> createState() => _QMathAppState();
}

class _QMathAppState extends State<QMathApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  PlayerProgress _progress = const PlayerProgress();
  bool _loading = true;
  bool _gameFlowActive = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    var saved = const PlayerProgress();
    try {
      saved = await widget.progressLoader();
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
    if (_gameFlowActive) return;
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;

    _gameFlowActive = true;
    var retry = true;
    var progressSaveFailed = false;
    try {
      while (retry && mounted) {
        retry = false;
        final result = await navigator.push<GameResult>(
          AppPageRoute<GameResult>(
            page: GameScreen(mode: mode, isPractice: practice),
          ),
        );
        if (result == null || !mounted) return;
        await Future<void>.delayed(AppPageRoute.reverseDuration);
        if (!mounted) return;

        final previous = _progress;
        var updated = previous;
        try {
          updated = await ProgressStore.record(result);
        } catch (_) {
          // The player still gets the result even if local persistence fails.
          progressSaveFailed = true;
        }
        if (!mounted) return;

        final isNewRecord =
            !result.isPractice &&
            (result.score > (previous.bestScore[result.mode.key] ?? 0) ||
                result.correct > (previous.bestCorrect[result.mode.key] ?? 0));
        final unlocked = newlyUnlockedAchievements(previous, updated);
        setState(() => _progress = updated);

        var actionTaken = false;
        await navigator.push<void>(
          AppPageRoute<void>(
            page: Builder(
              builder: (resultContext) {
                void complete(bool shouldRetry) {
                  if (actionTaken) return;
                  actionTaken = true;
                  retry = shouldRetry;
                  Navigator.of(resultContext).pop();
                }

                return ResultScreen(
                  result: result,
                  isNewRecord: isNewRecord,
                  newAchievements: unlocked,
                  onHome: () => complete(false),
                  onRetry: () => complete(true),
                );
              },
            ),
          ),
        );
        if (retry) {
          await Future<void>.delayed(AppPageRoute.reverseDuration);
        }
      }
    } finally {
      _gameFlowActive = false;
    }

    if (progressSaveFailed && mounted) {
      _messengerKey.currentState
        ?..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'O resultado foi exibido, mas não foi possível salvar o progresso.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: _navigatorKey,
    scaffoldMessengerKey: _messengerKey,
    title: 'QMath',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ThemeMode.system,
    builder: (context, child) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final overlay = isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark;
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlay.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
    home: _loading
        ? const HomeLoadingSkeleton()
        : MainShell(
            progress: _progress,
            onStart: _startGame,
            authService: widget.authService,
          ),
  );
}
