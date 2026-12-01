import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qmath/screens/auth_screen.dart';
import 'package:qmath/services/auth_service.dart';
import 'package:qmath/theme/app_theme.dart';

import 'helpers/fake_auth_repository.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);

  testWidgets('valida e-mail antes de chamar o backend', (tester) async {
    final repository = FakeAuthRepository();
    final auth = AuthService(repository);
    addTearDown(auth.dispose);
    addTearDown(repository.dispose);
    await _pumpAuth(tester, auth);

    await tester.enterText(find.byKey(const Key('auth-email-field')), 'invalido');
    await tester.tap(find.text('Enviar código'));
    await tester.pump();

    expect(repository.sentEmails, isEmpty);
    expect(find.text('Digite um e-mail válido para continuar.'), findsOneWidget);
    expect(find.text('Confira seu e-mail'), findsNothing);
  });

  testWidgets('envia código e conclui acesso sem senha', (tester) async {
    final repository = FakeAuthRepository();
    final auth = AuthService(repository);
    addTearDown(auth.dispose);
    addTearDown(repository.dispose);
    await _pumpAuth(tester, auth);

    await tester.enterText(
      find.byKey(const Key('auth-email-field')),
      '  jogador@qmath.app  ',
    );
    await tester.tap(find.text('Enviar código'));
    await tester.pumpAndSettle();

    expect(repository.sentEmails, ['jogador@qmath.app']);
    expect(find.text('Confira seu e-mail'), findsOneWidget);
    expect(find.text('Reenviar em 60s'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('auth-code-field')), '12345678');
    await tester.pumpAndSettle();

    expect(repository.verifiedCodes, ['12345678']);
    expect(auth.account?.email, 'jogador@qmath.app');
    expect(find.byType(AuthScreen), findsNothing);
  });

  testWidgets('código incorreto mostra erro sem criar sessão', (tester) async {
    final repository = FakeAuthRepository()
      ..verifyError = const AuthFailure('Código incorreto. Tente novamente.');
    final auth = AuthService(repository);
    addTearDown(auth.dispose);
    addTearDown(repository.dispose);
    await _pumpAuth(tester, auth);
    await _sendCode(tester);

    await tester.enterText(find.byKey(const Key('auth-code-field')), '12345678');
    await tester.pumpAndSettle();

    expect(find.text('Código incorreto. Tente novamente.'), findsOneWidget);
    expect(auth.isSignedIn, isFalse);
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('auth-code-field'))).controller?.text, '12345678');
  });

  testWidgets('permite reenviar após o intervalo e alterar o e-mail', (tester) async {
    final repository = FakeAuthRepository();
    final auth = AuthService(repository);
    addTearDown(auth.dispose);
    addTearDown(repository.dispose);
    await _pumpAuth(tester, auth);
    await _sendCode(tester);

    expect(find.text('Reenviar em 60s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 61));
    await tester.tap(find.text('Reenviar código'));
    await tester.pumpAndSettle();
    expect(repository.sentEmails, hasLength(2));
    expect(find.text('Reenviar em 60s'), findsOneWidget);

    await tester.tap(find.text('Alterar e-mail'));
    await tester.pumpAndSettle();
    expect(find.text('Entre no QMath'), findsOneWidget);
    expect(find.byKey(const Key('auth-code-field')), findsNothing);
  });

  testWidgets('falha de conexão não trava o envio', (tester) async {
    final repository = FakeAuthRepository()
      ..sendError = const AuthFailure('Verifique sua internet.');
    final auth = AuthService(repository);
    addTearDown(auth.dispose);
    addTearDown(repository.dispose);
    await _pumpAuth(tester, auth);

    await tester.enterText(
      find.byKey(const Key('auth-email-field')),
      'jogador@qmath.app',
    );
    await tester.tap(find.text('Enviar código'));
    await tester.pumpAndSettle();

    expect(find.text('Verifique sua internet.'), findsOneWidget);
    expect(find.text('Enviar código'), findsOneWidget);
    expect(find.text('Enviando código…'), findsNothing);
  });

  testWidgets('etapas não estouram em 320 dp com texto ampliado', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = FakeAuthRepository();
    final auth = AuthService(repository);
    addTearDown(auth.dispose);
    addTearDown(repository.dispose);
    await _pumpAuth(
      tester,
      auth,
      textScale: 1.25,
      dark: true,
      reduceMotion: true,
    );
    expect(tester.takeException(), isNull);

    await _sendCode(tester);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Alterar e-mail'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpAuth(
  WidgetTester tester,
  AuthService auth, {
  double textScale = 1,
  bool dark = false,
  bool reduceMotion = false,
}) async {
  await tester.pumpWidget(
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: child ?? const SizedBox.shrink(),
        ),
        home: AuthScreen(auth: auth),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _sendCode(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('auth-email-field')),
    'jogador@qmath.app',
  );
  await tester.tap(find.text('Enviar código'));
  await tester.pumpAndSettle();
}
