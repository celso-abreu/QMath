import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/main.dart';
import 'package:qmath/screens/main_shell.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:qmath/widgets/app_skeleton.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);

  testWidgets('skeleton permanece até o progresso real terminar de carregar', (
    tester,
  ) async {
    final loader = Completer<PlayerProgress>();
    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: QMathApp(progressLoader: () => loader.future),
      ),
    );
    await tester.pump();

    expect(find.byType(HomeLoadingSkeleton), findsOneWidget);
    expect(find.byType(AppSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(MainShell), findsNothing);

    loader.complete(const PlayerProgress());
    await tester.pumpAndSettle();

    expect(find.byType(HomeLoadingSkeleton), findsNothing);
    expect(find.byType(MainShell), findsOneWidget);
    expect(find.text('Arenas'), findsOneWidget);
  });

  testWidgets('skeleton respeita redução de movimento', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const HomeLoadingSkeleton(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppSkeletonScope), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
