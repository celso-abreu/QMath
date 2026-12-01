import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:qmath/models/game_mode.dart';
import 'package:qmath/screens/home_screen.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:qmath/theme/app_theme.dart';
import 'package:qmath/widgets/app_controls.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);
  testWidgets('abre uma arena e permite escolher treino livre', (tester) async {
    GameMode? startedMode;
    bool? startedPractice;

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

    expect(find.text('QMath'), findsNothing);
    expect(find.text('SUA ARENA MATEMÁTICA'), findsNothing);
    expect(find.text('Escolha seu desafio'), findsNothing);
    expect(find.text('Modo Brutal'), findsOneWidget);

    await tester.ensureVisible(find.text('Adição'));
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
    await tester.ensureVisible(find.text('Treino livre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Treino livre'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Começar treino'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Começar treino'));
    await tester.pump();
    expect(startedMode, isNull);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(startedMode, GameMode.addition);
    expect(startedPractice, isTrue);
  });

  testWidgets('não apresenta overflow em uma tela estreita', (tester) async {
    tester.view.physicalSize = const Size(640, 1400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        HomeScreen(
          progress: const PlayerProgress(),
          onStart: (mode, practice) {},
        ),
        dark: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(AppIconBadge), findsNWidgets(10));
    expect(find.text('+'), findsOneWidget);
    expect(find.text('x²'), findsOneWidget);
    expect(find.text('√'), findsOneWidget);
  });

  testWidgets('limites da lista não deixam deslocamento residual', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 1400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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

Widget _app(Widget home, {bool dark = false}) => LiquidGlassWidgets.wrap(
  brightnessResolver: Theme.maybeBrightnessOf,
  child: MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: home,
  ),
);
