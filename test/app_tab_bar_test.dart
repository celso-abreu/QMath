import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/theme/app_theme.dart';
import 'package:qmath/widgets/app_tab_bar.dart';
import 'package:qmath/widgets/glass_container.dart';

void main() {
  testWidgets('navegação usa vidro translúcido com desfoque real', (tester) async {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            bottomNavigationBar: AppTabBar(
              currentIndex: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      final navigation = find.byType(AppTabBar);
      final glass = tester.widget<GlassContainer>(
        find.descendant(of: navigation, matching: find.byType(GlassContainer)),
      );

      expect(
        find.descendant(of: navigation, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      expect(glass.blur, 28);
      expect(glass.opacity, lessThan(0.70));
    }
  });
}
