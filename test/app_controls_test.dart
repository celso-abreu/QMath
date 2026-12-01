import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/theme/app_theme.dart';
import 'package:qmath/widgets/app_controls.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);

  testWidgets('controles de navegação mantêm vidro real em repouso', (
    tester,
  ) async {
    var activations = 0;
    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: AppIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Voltar',
                onPressed: () => activations += 1,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final button = tester.widget<GlassButton>(find.byType(GlassButton));
    expect(button.useOwnLayer, isTrue);
    expect(button.enabled, isTrue);
    expect(button.label, 'Voltar');
    expect(button.settings?.thickness, greaterThan(0));
    expect(button.settings?.refractiveIndex, greaterThan(1));
    expect(tester.getSize(find.byType(AppIconButton)), const Size(48, 48));

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(activations, 1);
    expect(tester.takeException(), isNull);
  });
}
