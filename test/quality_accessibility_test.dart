import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/theme/app_theme.dart';
import 'package:qmath/widgets/app_controls.dart';

void main() {
  test('texto principal e botões mantêm contraste AA', () {
    expect(colorContrastRatio(AppTheme.ink, AppTheme.canvas), greaterThanOrEqualTo(4.5));
    expect(colorContrastRatio(AppTheme.muted, AppTheme.canvas), greaterThanOrEqualTo(4.5));
    expect(colorContrastRatio(Colors.white, const Color(0xFF006EDC)), greaterThanOrEqualTo(4.5));
    expect(colorContrastRatio(Colors.white, AppTheme.primaryDark), greaterThanOrEqualTo(4.5));
    expect(colorContrastRatio(const Color(0xFF53ACFF), AppTheme.darkCanvas), greaterThanOrEqualTo(4.5));
  });

  test('acentos escuros têm alternativa legível', () {
    expect(colorContrastRatio(AppTheme.greenBright, AppTheme.darkCanvas), greaterThanOrEqualTo(4.5));
    expect(colorContrastRatio(Colors.white, AppTheme.darkCanvas), greaterThanOrEqualTo(4.5));
  });

  testWidgets('botão primário mantém alvo mínimo e texto completo com zoom', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppButton(label: 'Continuar sem conta', onPressed: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(AppButton));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, lessThanOrEqualTo(320));
  });
}
