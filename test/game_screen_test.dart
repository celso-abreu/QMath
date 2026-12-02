import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/models/game_mode.dart';
import 'package:qmath/models/game_result.dart';
import 'package:qmath/screens/game_screen.dart';
import 'package:qmath/services/question_engine.dart';
import 'package:qmath/theme/app_theme.dart';
import 'package:qmath/utils/formatters.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);
  testWidgets('correção permanece legível e permite avançar manualmente', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final engine = QuestionEngine(random: math.Random(7));
    final question = engine.create(GameMode.multiplication, correct: 0);
    final wrongValue = question.options.firstWhere(
      (value) => !question.matches(value),
    );

    await tester.pumpWidget(
      _app(
        GameScreen(
          mode: GameMode.multiplication,
          isPractice: true,
          questionEngine: QuestionEngine(random: math.Random(7)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final wrongAnswer = find.text(
      formatAnswer(wrongValue, forceDecimal: question.hasDecimal),
    );
    await tester.ensureVisible(wrongAnswer);
    await tester.tap(wrongAnswer);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Correta:'), findsOneWidget);
    expect(find.text('Próxima'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('Questão 01'), findsOneWidget);

    await tester.ensureVisible(find.text('Próxima'));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Próxima'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Questão 02'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('partida é fixa e mantém X e pause no topo ao arrastar', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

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

    expect(
      find.descendant(
        of: find.byType(GameScreen),
        matching: find.byType(Scrollable),
      ),
      findsNothing,
    );
    final close = find.byIcon(Icons.close_rounded);
    final pause = find.byIcon(Icons.pause_rounded);
    final closeBefore = tester.getTopLeft(close);
    final pauseBefore = tester.getTopLeft(pause);

    await tester.dragFrom(const Offset(160, 280), const Offset(0, 180));
    await tester.pump();
    expect(tester.getTopLeft(close), closeBefore);
    expect(tester.getTopLeft(pause), pauseBefore);

    await tester.dragFrom(const Offset(160, 280), const Offset(0, -180));
    await tester.pump();
    expect(tester.getTopLeft(close), closeBefore);
    expect(tester.getTopLeft(pause), pauseBefore);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('tela fixa acomoda texto ampliado sem esconder alternativas', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final engine = QuestionEngine(random: math.Random(7));
    final question = engine.create(GameMode.equations, correct: 0);
    await tester.pumpWidget(
      _app(
        GameScreen(
          mode: GameMode.equations,
          isPractice: true,
          questionEngine: QuestionEngine(random: math.Random(7)),
        ),
        textScale: 1.4,
      ),
    );
    await tester.pumpAndSettle();

    for (final value in question.options) {
      final answer = find.text(
        formatAnswer(value, forceDecimal: question.hasDecimal),
      );
      expect(answer, findsOneWidget);
      expect(tester.getRect(answer).bottom, lessThanOrEqualTo(700));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('teclado responde, mantém preferência e volta às alternativas', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final engine = QuestionEngine(random: math.Random(7));
    final question = engine.create(GameMode.multiplication, correct: 0);
    await tester.pumpWidget(
      _app(
        GameScreen(
          mode: GameMode.multiplication,
          isPractice: true,
          questionEngine: QuestionEngine(random: math.Random(7)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Teclado'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(TextField), findsOneWidget);
    expect(_inputModeLabelColor(tester, 'keyboard'), AppTheme.primaryDark);
    expect(
      _inputModeLabelColor(tester, 'alternatives'),
      isNot(AppTheme.primaryDark),
    );
    expect(tester.takeException(), isNull);

    final typedAnswer = formatAnswer(question.answer);
    await tester.enterText(find.byType(TextField), typedAnswer);
    await tester.tap(find.text('Alternativas'));
    await tester.pump(const Duration(milliseconds: 100));
    // Switching input methods updates immediately; question changes still fade.
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Teclado'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      typedAnswer,
    );

    await tester.tap(find.text('Responder'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Resposta certa'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Questão 02'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, isEmpty);

    await tester.tap(find.text('Alternativas'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(_inputModeLabelColor(tester, 'alternatives'), AppTheme.primaryDark);
    expect(
      _inputModeLabelColor(tester, 'keyboard'),
      isNot(AppTheme.primaryDark),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('entrada inválida no teclado não consome resposta nem avança', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        GameScreen(
          mode: GameMode.multiplication,
          isPractice: true,
          questionEngine: QuestionEngine(random: math.Random(7)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teclado'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(find.byType(TextField), '1,,2');
    await tester.tap(find.text('Responder'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Digite um número válido.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2000));
    expect(find.text('Questão 01'), findsOneWidget);
    expect(find.textContaining('Correta:'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('teclado valida resposta decimal com vírgula na partida', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        GameScreen(
          mode: GameMode.brutal,
          isPractice: true,
          questionEngine: _DecimalQuestionEngine(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teclado'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Ex.: 3,5'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '3,5');
    await tester.tap(find.text('Responder'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Resposta certa'), findsOneWidget);
    expect(find.text('Correta: 3,5'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('retoma após sair do app durante o feedback', (tester) async {
    final engine = QuestionEngine(random: math.Random(7));
    final question = engine.create(GameMode.multiplication, correct: 0);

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

    await tester.tap(
      find.text(
        formatAnswer(question.answer, forceDecimal: question.hasDecimal),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Partida pausada'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Questão 02'), findsOneWidget);
    expect(find.text('Partida pausada'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _DecimalQuestionEngine extends QuestionEngine {
  @override
  MathQuestion create(GameMode mode, {required int correct}) =>
      const MathQuestion(
        expression: '7 ÷ 2 = ?',
        answer: 3.5,
        options: [3.5, 2.5, 4.5, 3],
        phase: 'Decimais',
        hasDecimal: true,
      );
}

Color? _inputModeLabelColor(WidgetTester tester, String mode) => tester
    .widget<Text>(
      find.descendant(
        of: find.byKey(ValueKey('answer-mode-$mode')),
        matching: find.text(mode == 'keyboard' ? 'Teclado' : 'Alternativas'),
      ),
    )
    .style
    ?.color;

Widget _app(Widget home, {double textScale = 1}) => LiquidGlassWidgets.wrap(
  brightnessResolver: Theme.maybeBrightnessOf,
  child: MaterialApp(
    theme: AppTheme.light,
    home: home,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child ?? const SizedBox.shrink(),
    ),
  ),
);
