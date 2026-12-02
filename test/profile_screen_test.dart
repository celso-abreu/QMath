import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/services/auth_service.dart';
import 'package:qmath/screens/profile_screen.dart';
import 'package:qmath/services/progress_store.dart';
import 'package:qmath/theme/app_theme.dart';
import 'package:qmath/widgets/stat_card.dart';

import 'helpers/fake_auth_repository.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);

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

  testWidgets('conta entra pelo link e sai sem apagar o progresso', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    final auth = AuthService(repository);
    addTearDown(auth.dispose);
    addTearDown(repository.dispose);
    const progress = PlayerProgress(sessions: 3, totalCorrect: 12);
    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: MaterialApp(
          theme: AppTheme.light,
          home: ProfileScreen(progress: progress, authService: auth),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Entrar ou criar conta'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('auth-email-field')),
      'jogador@qmath.app',
    );
    await tester.tap(find.text('Enviar link de acesso'));
    await tester.pumpAndSettle();
    expect(find.text('Aguardando confirmação'), findsOneWidget);
    repository.completeSignIn();
    await tester.pumpAndSettle();

    expect(find.text('jogador@qmath.app'), findsOneWidget);
    expect(find.text('Conta conectada'), findsOneWidget);
    expect(find.text('Entrar ou criar conta'), findsNothing);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Sair da conta?'), findsOneWidget);
    await tester.tap(find.text('Sair').last);
    await tester.pumpAndSettle();

    expect(repository.signOutCalls, 1);
    expect(auth.isSignedIn, isFalse);
    expect(find.text('Entrar ou criar conta'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });
}
