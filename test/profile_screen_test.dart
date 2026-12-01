import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/screens/profile_screen.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:qmath/theme/app_theme.dart';
import 'package:qmath/widgets/stat_card.dart';

void main() {
  testWidgets('progresso refinado não estoura em 320 dp com texto ampliado', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const ProfileScreen(
          progress: PlayerProgress(
            sessions: 24,
            totalCorrect: 286,
            bestStreak: 18,
            bestCorrect: {'mix': 27, 'add': 22},
            bestScore: {'mix': 18420, 'add': 9280},
          ),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.25)),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SUA JORNADA'), findsOneWidget);
    expect(find.text('META 300'), findsOneWidget);
    expect(find.byType(StatCardGroup), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Partidas recentes'));
    await tester.pumpAndSettle();
    expect(find.text('Sua história começa aqui'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
