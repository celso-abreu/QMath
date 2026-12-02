import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:qmath/screens/main_shell.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:qmath/theme/app_theme.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);

  testWidgets('navega entre início, ranking e progresso pelas abas', (
    tester,
  ) async {
    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: MaterialApp(
          theme: AppTheme.light,
          home: MainShell(
            progress: const PlayerProgress(),
            onStart: (mode, practice) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Arenas'), findsOneWidget);
    expect(find.byTooltip('Abrir meu progresso'), findsNothing);
    expect(find.byTooltip('Ver progresso'), findsOneWidget);

    await tester.tap(find.byTooltip('Ver progresso'));
    await tester.pumpAndSettle();
    expect(find.text('Seu progresso'), findsOneWidget);
    expect(find.text('Recordes por arena'), findsOneWidget);
    await tester.tap(find.text('Início').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ranking').first);
    await tester.pumpAndSettle();
    expect(find.text('Seu ranking começa aqui'), findsOneWidget);
    await tester.tap(find.text('Escolher desafio'));
    await tester.pumpAndSettle();
    expect(find.text('Arenas'), findsOneWidget);

    await tester.tap(find.text('Progresso').last);
    await tester.pumpAndSettle();

    expect(find.text('Seu progresso'), findsOneWidget);
    expect(find.text('Recordes por arena'), findsOneWidget);
  });

  testWidgets('transição entre abas preserva a rolagem do início', (
    tester,
  ) async {
    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: MaterialApp(
          theme: AppTheme.light,
          home: MainShell(
            progress: const PlayerProgress(),
            onStart: (mode, practice) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scroll = find.byKey(const PageStorageKey('home-scroll'));
    await tester.drag(scroll, const Offset(0, -180));
    await tester.pumpAndSettle();
    final scrollable = tester.state<ScrollableState>(
      find.descendant(of: scroll, matching: find.byType(Scrollable)),
    );
    final previousOffset = scrollable.position.pixels;
    expect(previousOffset, greaterThan(0));

    await tester.tap(find.text('Progresso').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Início').last);
    await tester.pumpAndSettle();

    final restored = tester.state<ScrollableState>(
      find.descendant(of: scroll, matching: find.byType(Scrollable)),
    );
    expect(restored.position.pixels, closeTo(previousOffset, 1));
  });
}
