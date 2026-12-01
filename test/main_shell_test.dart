import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:qmath/screens/main_shell.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:qmath/theme/app_theme.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);

  testWidgets('navega entre início e progresso pelas abas', (tester) async {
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
    expect(find.text('Ver progresso'), findsNothing);
    await tester.tap(find.text('Progresso').last);
    await tester.pumpAndSettle();

    expect(find.text('Seu progresso'), findsOneWidget);
    expect(find.text('Recordes por arena'), findsOneWidget);
  });
}
