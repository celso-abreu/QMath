import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/models/game_mode.dart';
import 'package:qmath/models/game_result.dart';
import 'package:qmath/screens/result_screen.dart';
import 'package:qmath/theme/app_theme.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);
  testWidgets('result actions stay visible and work on a narrow phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    var retries = 0;
    var homeVisits = 0;
    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: MaterialApp(
        theme: AppTheme.light,
        home: ResultScreen(
          result: GameResult(
            mode: GameMode.addition,
            score: 1200,
            level: 2,
            correct: 8,
            mistakes: 1,
            bestStreak: 5,
            isPractice: false,
            finishedAt: DateTime(2026, 11, 30),
          ),
          isNewRecord: false,
          onRetry: () => retries += 1,
          onHome: () => homeVisits += 1,
        ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final retry = find.text('Jogar novamente');
    final home = find.text('Escolher outro desafio');
    expect(retry, findsOneWidget);
    expect(home, findsOneWidget);
    expect(tester.getRect(retry).bottom, lessThan(700));
    expect(tester.getRect(home).bottom, lessThanOrEqualTo(700));
    expect(tester.takeException(), isNull);

    await tester.tap(retry);
    await tester.tap(home);
    expect(retries, 1);
    expect(homeVisits, 1);
  });
}
