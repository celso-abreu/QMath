import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/models/game_mode.dart';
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

Widget _app(Widget home) => LiquidGlassWidgets.wrap(
  brightnessResolver: Theme.maybeBrightnessOf,
  child: MaterialApp(theme: AppTheme.light, home: home),
);
