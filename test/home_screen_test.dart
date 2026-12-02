import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:qmath/models/game_mode.dart';
import 'package:qmath/screens/home_screen.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:qmath/theme/app_theme.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);

  testWidgets('abre uma arena e permite escolher treino livre', (tester) async {
    GameMode? startedMode;
    bool? startedPractice;
    _setSurface(tester);

    await tester.pumpWidget(
      _app(
        HomeScreen(
          progress: const PlayerProgress(),
          onStart: (mode, practice) {
            startedMode = mode;
            startedPractice = practice;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('QMath'), findsOneWidget);
    expect(find.text('Sua arena matemática'), findsOneWidget);
    expect(find.text('Modo Brutal'), findsOneWidget);
    expect(find.text('Seu progresso'), findsNothing);
    expect(find.text('Equações'), findsNothing);

    await _reveal(tester, find.text('Adição'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adição'));
    await tester.pumpAndSettle();
    expect(find.text('Desafio'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is GlassButton && widget.label == 'Fechar',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Desafio'), findsNothing);

    await tester.tap(find.text('Adição'));
    await tester.pumpAndSettle();
    await _reveal(tester, find.text('Treino livre'));
    await tester.tap(find.text('Treino livre'));
    await tester.pumpAndSettle();
    await _reveal(tester, find.text('Começar treino'));
    await tester.tap(find.text('Começar treino'));
    await tester.pump();
    expect(startedMode, isNull);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(startedMode, GameMode.addition);
    expect(startedPractice, isTrue);
  });

  testWidgets('CTA principal inicia um desafio Brutal', (tester) async {
    GameMode? startedMode;
    bool? startedPractice;
    _setSurface(tester);
    await tester.pumpWidget(
      _app(
        HomeScreen(
          progress: const PlayerProgress(),
          onStart: (mode, practice) {
            startedMode = mode;
            startedPractice = practice;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jogar agora'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jogar Brutal'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(startedMode, GameMode.brutal);
    expect(startedPractice, isFalse);
  });

  testWidgets('divulgação progressiva mantém todas as arenas acessíveis', (
    tester,
  ) async {
    _setSurface(tester, width: 320, height: 700);
    await tester.pumpWidget(
      _app(
        HomeScreen(
          progress: const PlayerProgress(),
          onStart: (mode, practice) {},
        ),
        dark: true,
        textScale: 2,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('+'), findsOneWidget);

    await _reveal(tester, find.text('Avançadas'));
    await tester.tap(find.text('Avançadas'));
    await tester.pumpAndSettle();
    expect(find.text('Adição'), findsNothing);
    expect(find.text('Equações'), findsOneWidget);
    expect(find.text('x²'), findsOneWidget);
    expect(find.text('√'), findsOneWidget);
    await _reveal(tester, find.text('Equações'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('layout largo mostra os dois grupos sem controle segmentado', (
    tester,
  ) async {
    _setSurface(tester, width: 1024, height: 768);
    await tester.pumpWidget(
      _app(
        HomeScreen(
          progress: const PlayerProgress(),
          onStart: (mode, practice) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Essenciais'), findsOneWidget);
    expect(find.text('Avançadas'), findsOneWidget);
    expect(find.text('Equações'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('resumo usa progresso real e abre a seção correspondente', (
    tester,
  ) async {
    var progressRequested = false;
    _setSurface(tester);
    await tester.pumpWidget(
      _app(
        HomeScreen(
          progress: const PlayerProgress(
            sessions: 12,
            totalCorrect: 98,
            bestStreak: 9,
            bestCorrect: {'add': 22},
          ),
          onStart: (mode, practice) {},
          onOpenProgress: () => progressRequested = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Seu progresso'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('98'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('Recorde: 22 acertos'), findsOneWidget);
    await tester.tap(find.byTooltip('Ver progresso'));
    expect(progressRequested, isTrue);

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('QMath'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sheet permanece utilizável com texto a 200%', (tester) async {
    _setSurface(tester, width: 320, height: 700);
    await tester.pumpWidget(
      _app(
        HomeScreen(
          progress: const PlayerProgress(),
          onStart: (mode, practice) {},
        ),
        textScale: 2,
      ),
    );
    await tester.pumpAndSettle();
    await _reveal(tester, find.text('Adição'));
    await tester.tap(find.text('Adição'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _reveal(tester, find.text('Treino livre'));
    await tester.tap(find.text('Treino livre'));
    await tester.pumpAndSettle();
    await _reveal(tester, find.text('Começar treino'));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byTooltip('Fechar'));
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Desafio'), findsNothing);
  });

  testWidgets('limites da lista não deixam deslocamento residual', (
    tester,
  ) async {
    _setSurface(tester, width: 320, height: 700);
    await tester.pumpWidget(
      _app(
        HomeScreen(
          progress: const PlayerProgress(),
          onStart: (mode, practice) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.widget.physics, isNot(isA<BouncingScrollPhysics>()));
    expect(
      scrollable.widget.physics,
      isNot(isA<AlwaysScrollableScrollPhysics>()),
    );

    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();
    final bottomGesture = await tester.startGesture(const Offset(160, 560));
    await bottomGesture.moveBy(const Offset(0, -180));
    await bottomGesture.up();
    await tester.pumpAndSettle();
    expect(scrollable.position.pixels, scrollable.position.maxScrollExtent);

    scrollable.position.jumpTo(0);
    await tester.pump();
    final topGesture = await tester.startGesture(const Offset(160, 220));
    await topGesture.moveBy(const Offset(0, 180));
    await topGesture.up();
    await tester.pumpAndSettle();
    expect(scrollable.position.pixels, 0);
    expect(tester.takeException(), isNull);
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

void _setSurface(
  WidgetTester tester, {
  double width = 390,
  double height = 844,
}) {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = Size(width * 2, height * 2);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Widget _app(Widget home, {bool dark = false, double textScale = 1}) =>
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child ?? const SizedBox.shrink(),
        ),
        home: home,
      ),
    );
