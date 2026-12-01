import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/theme/app_theme.dart';
import 'package:qmath/widgets/app_tab_bar.dart';
import 'package:qmath/widgets/liquid_glass.dart';

void main() {
  testWidgets('navegação usa óptica líquida e seleção fluida', (tester) async {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      var currentIndex = 0;
      await tester.pumpWidget(
        MaterialApp(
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
      );

      final navigation = find.byType(AppTabBar);
      final glass = tester.widget<LiquidGlass>(
        find.descendant(of: navigation, matching: find.byType(LiquidGlass)),
      );

      expect(
        find.descendant(of: navigation, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: navigation, matching: find.byType(AnimatedAlign)),
        findsOneWidget,
      );
      expect(glass.blur, 20);
      expect(glass.magnification, greaterThan(1));

      await tester.tap(find.text('Progresso'));
      await tester.pump();
      final selection = tester.widget<AnimatedAlign>(
        find.descendant(of: navigation, matching: find.byType(AnimatedAlign)),
      );
      expect(selection.alignment, Alignment.centerRight);
      await tester.pump(const Duration(milliseconds: 300));
    }
  });
}
