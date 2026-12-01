import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/theme/app_theme.dart';
import 'package:qmath/widgets/app_tab_bar.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);

  testWidgets('navegação usa Liquid Glass e seleção fluida da biblioteca', (
    tester,
  ) async {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      var currentIndex = 0;
      await tester.pumpWidget(
        LiquidGlassWidgets.wrap(
          brightnessResolver: Theme.maybeBrightnessOf,
          child: MaterialApp(
            theme: theme,
            home: StatefulBuilder(
              builder: (context, setState) => Scaffold(
                bottomNavigationBar: AppTabBar(
                  currentIndex: currentIndex,
                  onChanged: (index) => setState(() => currentIndex = index),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final navigation = find.byType(AppTabBar);
      final bar = tester.widget<GlassTabBar>(
        find.descendant(of: navigation, matching: find.byType(GlassTabBar)),
      );

      expect(bar.tabs, hasLength(2));
      expect(bar.enableBlend, isTrue);
      expect(bar.groupBackdrop, isTrue);
      expect(bar.maskingQuality, MaskingQuality.high);
      expect(bar.settings?.blur, 4);
      expect(bar.innerBlur, 0);
      expect(bar.indicatorLens?.enabled, isFalse);
      expect(bar.indicatorJelly?.trailingBounce, 0);
      expect(bar.springDescription, isNotNull);
      expect(
        tester
            .widget<AnimatedGlassIndicator>(
              find.byKey(const ValueKey('persistent-selection-lens')),
            )
            .thickness,
        1,
      );

      await tester.tap(find.text('Progresso').last);
      await tester.pump(const Duration(milliseconds: 400));

      final updatedBar = tester.widget<GlassTabBar>(
        find.descendant(of: navigation, matching: find.byType(GlassTabBar)),
      );
      expect(updatedBar.selectedIndex, 1);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Início').last),
      );
      await tester.pump();
      expect(
        tester
            .widget<AnimatedGlassIndicator>(
              find.byKey(const ValueKey('persistent-selection-lens')),
            )
            .thickness,
        0,
      );
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester
            .widget<AnimatedGlassIndicator>(
              find.byKey(const ValueKey('persistent-selection-lens')),
            )
            .thickness,
        1,
      );
    }
  });
}
