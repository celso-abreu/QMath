import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/models/achievement.dart';
import 'package:qmath/models/game_mode.dart';
import 'package:qmath/models/game_result.dart';
import 'package:qmath/screens/auth_screen.dart';
import 'package:qmath/screens/game_screen.dart';
import 'package:qmath/screens/home_screen.dart';
import 'package:qmath/screens/main_shell.dart';
import 'package:qmath/screens/result_screen.dart';
import 'package:qmath/screens/ranking_screen.dart';
import 'package:qmath/screens/profile_screen.dart';
import 'package:qmath/services/auth_service.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:qmath/services/question_engine.dart';
import 'package:qmath/theme/app_theme.dart';
import 'package:qmath/utils/formatters.dart';
import 'package:qmath/widgets/app_skeleton.dart';

import '../../test/helpers/fake_auth_repository.dart';

const _captureKey = ValueKey<String>('visual-capture-root');

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);
  await _loadReviewFont('Roboto', 'tool/screenshots/fonts/Roboto.ttf');
  await _loadReviewFont(
    'MaterialIcons',
    'tool/screenshots/fonts/MaterialIcons-Regular.otf',
  );
  Directory('tool/screenshots/goldens').createSync(recursive: true);

  group('QMath visual review', () {
    tearDownAll(() async {
      await _reviewAuth.dispose();
      await _signedInAuth.dispose();
      await _reviewRepository.dispose();
      await _signedInRepository.dispose();
    });

    testWidgets('home and mode selection in light theme', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(_app(MainShell(
        progress: _progress,
        onStart: _noop,
        authService: _reviewAuth,
      )));
      await _capture(tester, '01-home-light');

      await _reveal(tester, find.text('Avançadas'));
      await tester.tap(find.text('Avançadas'));
      await tester.pumpAndSettle();
      await _reveal(tester, find.text('Equações'));
      await tester.pumpAndSettle();
      await _capture(tester, '02-home-arenas-light');

      await tester.drag(
        find.byKey(const PageStorageKey('home-scroll')),
        const Offset(0, 100),
      );
      await tester.pumpAndSettle();
      await _capture(tester, '21-home-glass-light');

      await _reveal(tester, find.text('Essenciais'));
      await tester.tap(find.text('Essenciais'));
      await tester.pumpAndSettle();
      await _reveal(tester, find.text('Adição'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adição'));
      await tester.pumpAndSettle();
      await _capture(tester, '03-mode-sheet-light');

      await _reveal(tester, find.text('Treino livre'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Treino livre'));
      await tester.pumpAndSettle();
      await _capture(tester, '04-mode-sheet-practice-light');
    });

    testWidgets('game, answer feedback and pause dialog', (tester) async {
      _setSurface(tester);
      final question = QuestionEngine(
        random: math.Random(7),
      ).create(GameMode.multiplication, correct: 0);
      await tester.pumpWidget(
        _app(
          GameScreen(
            mode: GameMode.multiplication,
            isPractice: false,
            questionEngine: QuestionEngine(random: math.Random(7)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));
      await _capture(tester, '05-game-light', settle: false);

      await tester.tap(find.text('Teclado'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(
        find.byType(TextField),
        formatAnswer(question.answer, forceDecimal: question.hasDecimal),
      );
      await _capture(tester, '28-game-keyboard-light', settle: false);
      await tester.tap(find.text('Alternativas'));
      await tester.pump(const Duration(milliseconds: 100));

      final answer = find.text(
        formatAnswer(question.answer, forceDecimal: question.hasDecimal),
      );
      await tester.ensureVisible(answer.last);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(answer.last);
      await tester.pump(const Duration(milliseconds: 140));
      await _capture(tester, '06-game-correct-light', settle: false);
      await _disposeTree(tester);

      final wrongValue = question.options.firstWhere(
        (value) => !question.matches(value),
      );
      await tester.pumpWidget(
        _app(
          GameScreen(
            mode: GameMode.multiplication,
            isPractice: false,
            questionEngine: QuestionEngine(random: math.Random(7)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));
      final wrongAnswer = find.text(
        formatAnswer(wrongValue, forceDecimal: question.hasDecimal),
      );
      await tester.ensureVisible(wrongAnswer.last);
      await tester.tap(wrongAnswer.last);
      await tester.pump(const Duration(milliseconds: 140));
      await _capture(tester, '19-game-incorrect-light', settle: false);
      await _disposeTree(tester);

      await tester.pumpWidget(
        _app(
          const GameScreen(mode: GameMode.addition, isPractice: false),
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(find.byTooltip('Pausar desafio'));
      await tester.pumpAndSettle();
      await _capture(tester, '07-game-dialog-light');
      await _disposeTree(tester);
    });

    testWidgets('result variants', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(
        _app(
          _resultScreen(isNewRecord: true, showNewAchievement: true),
        ),
      );
      await _capture(tester, '08-result-record-light');
      await _disposeTree(tester);

      final practiceResult = GameResult(
        mode: GameMode.fractions,
        score: 0,
        level: 3,
        correct: 14,
        mistakes: 3,
        bestStreak: 8,
        isPractice: true,
        finishedAt: DateTime(2026, 11, 30, 12),
      );
      await tester.pumpWidget(
        _app(_resultScreen(result: practiceResult)),
      );
      await _capture(tester, '09-result-practice-light');
    });

    testWidgets('profile sections', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(_app(MainShell(
        progress: _progress,
        onStart: _noop,
        authService: _reviewAuth,
      )));
      await tester.tap(find.text('Progresso').last);
      await tester.pumpAndSettle();
      await _capture(tester, '10-profile-light');

      await tester.ensureVisible(find.text('Conquistas').last);
      await tester.pumpAndSettle();
      await _capture(tester, '11-profile-achievements-light');

      await tester.ensureVisible(find.textContaining('28/11/2026'));
      await tester.pumpAndSettle();
      await _capture(tester, '12-profile-history-light');
    });

    testWidgets('main screens in dark theme', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(
        _app(MainShell(
        progress: _progress,
        onStart: _noop,
        authService: _reviewAuth,
      ), dark: true),
      );
      await _capture(tester, '13-home-dark');
      await _reveal(tester, find.text('Avançadas'));
      await tester.tap(find.text('Avançadas'));
      await tester.pumpAndSettle();
      await _capture(tester, '37-home-advanced-dark');
      await _reveal(tester, find.text('Essenciais'));
      await tester.tap(find.text('Essenciais'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _app(
          const GameScreen(mode: GameMode.brutal, isPractice: false),
          dark: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));
      await _capture(tester, '14-game-dark', settle: false);
      await _disposeTree(tester);

      await tester.pumpWidget(
        _app(_resultScreen(isNewRecord: true), dark: true),
      );
      await _capture(tester, '15-result-dark');

      await tester.pumpWidget(
        _app(MainShell(
        progress: _progress,
        onStart: _noop,
        authService: _reviewAuth,
      ), dark: true),
      );
      await tester.tap(find.text('Progresso').last);
      await tester.pumpAndSettle();
      await _capture(tester, '16-profile-dark');
    });

    testWidgets('ranking and loading states', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(
        _app(MainShell(
        progress: _progress,
        onStart: _noop,
        authService: _reviewAuth,
      )),
      );
      await tester.tap(find.text('Ranking').first);
      await tester.pumpAndSettle();
      await _capture(tester, '22-ranking-light');
      await _disposeTree(tester);

      await tester.pumpWidget(
        _app(MainShell(
        progress: _progress,
        onStart: _noop,
        authService: _reviewAuth,
      ), dark: true),
      );
      await tester.tap(find.text('Ranking').first);
      await tester.pumpAndSettle();
      await _capture(tester, '23-ranking-dark');
      await tester.ensureVisible(find.text('18.420'));
      await tester.pumpAndSettle();
      await _capture(tester, '35-ranking-champion-dark');
      await _disposeTree(tester);

      await tester.pumpWidget(
        _app(
          RankingScreen(progress: const PlayerProgress(), onPlay: () {}),
        ),
      );
      await _capture(tester, '24-ranking-empty-light');
      await _disposeTree(tester);

      await tester.pumpWidget(_app(const HomeLoadingSkeleton()));
      await _capture(tester, '25-loading-skeleton-light');
      await _disposeTree(tester);

      await tester.pumpWidget(
        _app(RankingScreen(
          progress: _longRankingProgress,
          onPlay: () {},
          referenceDate: DateTime(2026, 11, 30),
        )),
      );
      await _capture(tester, '33-ranking-classification-light');
      await tester.ensureVisible(find.text('Classificação'));
      await tester.pumpAndSettle();
      await _capture(tester, '34-ranking-rows-light');
    });

    testWidgets('email authentication and connected account', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(_app(AuthScreen(auth: _reviewAuth)));
      await _capture(tester, '29-auth-email-light');

      await tester.enterText(
        find.byKey(const Key('auth-email-field')),
        'jogador@qmath.app',
      );
      await tester.tap(find.text('Enviar link de acesso'));
      await tester.pumpAndSettle();
      await _capture(tester, '30-auth-confirmation-light');
      await _disposeTree(tester);

      await tester.pumpWidget(
        _app(
          ProfileScreen(progress: _progress, authService: _signedInAuth),
          dark: true,
        ),
      );
      await _capture(tester, '31-profile-account-dark');
      await _disposeTree(tester);

      _setSurface(tester, width: 320, height: 700);
      await tester.pumpWidget(_app(AuthScreen(auth: _reviewAuth), dark: true));
      await _capture(tester, '32-auth-email-narrow-dark');
    });

    testWidgets('narrow phone and tablet layouts', (tester) async {
      _setSurface(tester, width: 320, height: 700);
      await tester.pumpWidget(
        _app(MainShell(
        progress: _progress,
        onStart: _noop,
        authService: _reviewAuth,
      ), dark: true),
      );
      await _capture(tester, '17-home-narrow-dark');
      await _disposeTree(tester);
      await tester.pumpWidget(_app(
        HomeScreen(progress: _progress, onStart: _noop),
        textScale: 2,
      ));
      await tester.pumpAndSettle();
      await _capture(tester, '38-home-zoom-light');
      await _reveal(tester, find.text('Avançadas'));
      await tester.tap(find.text('Avançadas'));
      await tester.pumpAndSettle();
      await _capture(tester, '39-home-advanced-zoom-light');
      await _reveal(tester, find.text('Essenciais'));
      await tester.tap(find.text('Essenciais'));
      await tester.pumpAndSettle();
      await _reveal(tester, find.text('Adição'));
      await tester.tap(find.text('Adição'));
      await tester.pumpAndSettle();
      await _capture(tester, '41-mode-sheet-zoom-light');
      await _disposeTree(tester);
      await tester.pumpWidget(_app(MainShell(
        progress: _progress,
        onStart: _noop,
        authService: _reviewAuth,
      ), dark: true));
      await tester.tap(find.text('Ranking').first);
      await tester.pumpAndSettle();
      await _capture(tester, '26-ranking-narrow-dark');
      await tester.pumpWidget(_app(RankingScreen(
        progress: _longRankingProgress,
        onPlay: () {},
        referenceDate: DateTime(2026, 11, 30),
      ), dark: true, textScale: 2));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Classificação'));
      await _capture(tester, '36-ranking-zoom-dark');
      await _disposeTree(tester);

      await tester.pumpWidget(
        _app(
          GameScreen(
            mode: GameMode.multiplication,
            isPractice: false,
            questionEngine: QuestionEngine(random: math.Random(7)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));
      await _capture(tester, '27-game-narrow-light', settle: false);
      await _disposeTree(tester);

      await tester.pumpWidget(_app(_resultScreen()));
      await _capture(tester, '20-result-narrow-light');

      _setSurface(tester, width: 1024, height: 768, density: 1);
      await tester.pumpWidget(_app(MainShell(
        progress: _progress,
        onStart: _noop,
        authService: _reviewAuth,
      )));
      await _capture(tester, '18-home-tablet-light');
      await _disposeTree(tester);
      _setSurface(tester);
      await tester.pumpWidget(_app(HomeScreen(
        progress: const PlayerProgress(),
        onStart: _noop,
      )));
      await _capture(tester, '40-home-empty-light');
    });
  });
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  final height =
      tester.view.physicalSize.height / tester.view.devicePixelRatio;
  for (var attempt = 0; attempt < 14; attempt++) {
    final rect = tester.getRect(finder);
    if (rect.top >= 0 && rect.bottom <= height) {
      await tester.pumpAndSettle();
      return;
    }
    final scrollable = Scrollable.of(finder.evaluate().single);
    final position = scrollable.position;
    final delta = rect.top < 0 ? rect.top - 48 : rect.bottom - height + 48;
    position.jumpTo(
      (position.pixels + delta).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    await tester.pumpAndSettle();
  }
  fail('O alvo ${finder.description} não ficou visível após rolar a tela.');
}

void _noop(GameMode mode, bool practice) {}

Future<void> _loadReviewFont(String family, String path) async {
  final file = File(path);
  if (!file.existsSync()) {
    throw StateError(
      'Missing $family review font. Run tool/screenshots/prepare_fonts.sh first.',
    );
  }
  final bytes = file.readAsBytesSync();
  final loader = FontLoader(family)
    ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  await loader.load();
}

void _setSurface(
  WidgetTester tester, {
  double width = 390,
  double height = 844,
  double density = 2,
}) {
  tester.view.devicePixelRatio = density;
  tester.view.physicalSize = Size(width * density, height * density);
  tester.view.padding = FakeViewPadding(
    top: 24 * density,
    bottom: 24 * density,
  );
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);
}

Widget _app(Widget home, {bool dark = false, double textScale = 1}) => LiquidGlassWidgets.wrap(
  brightnessResolver: Theme.maybeBrightnessOf,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    // Explicitly replace the Ahem test fallback in button-specific styles too.
    theme: _reviewTheme(AppTheme.light),
    darkTheme: _reviewTheme(AppTheme.dark),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: home,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: true,
        textScaler: TextScaler.linear(textScale),
      ),
      child: RepaintBoundary(key: _captureKey, child: child),
    ),
  ),
);

ThemeData _reviewTheme(ThemeData theme) => theme.copyWith(
  textTheme: theme.textTheme.apply(fontFamily: 'Roboto'),
  primaryTextTheme: theme.primaryTextTheme.apply(fontFamily: 'Roboto'),
  textButtonTheme: TextButtonThemeData(
    style: theme.textButtonTheme.style?.copyWith(
      textStyle: const WidgetStatePropertyAll<TextStyle>(
        TextStyle(
          fontFamily: 'Roboto',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  ),
);

Future<void> _capture(
  WidgetTester tester,
  String filename, {
  bool settle = true,
}) async {
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 40));
  }
  await expectLater(
    find.byKey(_captureKey),
    matchesGoldenFile('goldens/$filename.png'),
  );
}

Future<void> _disposeTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 20));
}

final _progress = PlayerProgress(
  sessions: 24,
  totalCorrect: 286,
  bestStreak: 18,
  bestCorrect: const {
    'mix': 27,
    'add': 22,
    'sub': 18,
    'mul': 25,
    'div': 16,
    'percent': 19,
    'power': 14,
    'root': 17,
    'fraction': 12,
    'expression': 15,
    'equation': 13,
  },
  bestScore: const {
    'mix': 18420,
    'add': 9280,
    'sub': 7640,
    'mul': 11250,
    'div': 6890,
    'percent': 8340,
    'power': 5980,
    'root': 7260,
    'fraction': 5180,
    'expression': 6470,
    'equation': 5720,
  },
  history: [
    GameRecord(
      modeKey: 'mix',
      score: 18420,
      correct: 27,
      level: 6,
      streak: 14,
      finishedAt: DateTime(2026, 11, 30, 18, 42),
    ),
    GameRecord(
      modeKey: 'mul',
      score: 11250,
      correct: 25,
      level: 6,
      streak: 12,
      finishedAt: DateTime(2026, 11, 28, 9, 15),
    ),
    GameRecord(
      modeKey: 'add',
      score: 9280,
      correct: 22,
      level: 5,
      streak: 10,
      finishedAt: DateTime(2026, 11, 25, 20, 5),
    ),
  ],
);

ResultScreen _resultScreen({
  GameResult? result,
  bool isNewRecord = false,
  bool showNewAchievement = false,
}) => ResultScreen(
      result:
          result ??
          GameResult(
            mode: GameMode.brutal,
            score: 18420,
            level: 6,
            correct: 27,
            mistakes: 1,
            bestStreak: 14,
            isPractice: false,
            finishedAt: DateTime(2026, 11, 30, 18, 42),
          ),
      isNewRecord: isNewRecord,
      newAchievements: showNewAchievement
          ? [
              gameAchievements.firstWhere(
                (achievement) => achievement.id == AchievementId.brutalFifteen,
              ),
            ]
          : const [],
      onRetry: () {},
      onHome: () {},
    );


final _reviewRepository = FakeAuthRepository();
final _reviewAuth = AuthService(_reviewRepository);
final _signedInRepository = FakeAuthRepository(
  initialAccount: const AuthAccount(email: 'jogador@qmath.app'),
);
final _signedInAuth = AuthService(_signedInRepository);

final _longRankingProgress = PlayerProgress(history: [
  ..._progress.history,
  GameRecord(modeKey: 'div', score: 6890, correct: 16, level: 5, streak: 9, finishedAt: DateTime(2026, 11, 22, 17)),
]);
