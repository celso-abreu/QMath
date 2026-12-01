import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qmath/models/game_mode.dart';
import 'package:qmath/screens/home_screen.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:qmath/theme/app_theme.dart';

void main() {
  testWidgets('abre uma arena e permite escolher treino livre', (tester) async {
    GameMode? startedMode;
    bool? startedPractice;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(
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
    expect(find.text('Modo Brutal'), findsOneWidget);

    await tester.ensureVisible(find.text('Adição'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adição'));
    await tester.pumpAndSettle();
    expect(find.text('Desafio'), findsOneWidget);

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
      MaterialApp(
        theme: AppTheme.dark,
        home: HomeScreen(
          progress: const PlayerProgress(),
          onStart: (mode, practice) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
