import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  AuthAccount? get currentAccount => _accountFrom(_client.auth.currentUser);

  @override
  Stream<AuthAccount?> get accountChanges =>
      _client.auth.onAuthStateChange.map((state) => _accountFrom(state.session?.user));

  @override
  Future<void> sendCode(String email) async {
    try {
      await _client.auth.signInWithOtp(
        email: email,
        emailRedirectTo: 'qmath://auth-callback',
        shouldCreateUser: true,
      );
    } on AuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    } on Exception {
      throw const AuthFailure(_connectionMessage);
    }
  }

  @override
  Future<void> verifyCode(String email, String code) async {
    try {
      final response = await _client.auth.verifyOTP(
        email: email,
        token: code,
        type: OtpType.email,
      );
      if (response.session == null || response.user == null) {
        throw const AuthFailure(
          'O código foi aceito, mas não foi possível iniciar a sessão. Tente novamente.',
        );
      }
    } on AuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    } on AuthFailure {
      rethrow;
    } on Exception {
      throw const AuthFailure(_connectionMessage);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    } on Exception {
      throw const AuthFailure(_connectionMessage);
    }
  }

  AuthAccount? _accountFrom(User? user) {
    final email = user?.email;
    return email == null || email.isEmpty ? null : AuthAccount(email: email);
  }

  static const _connectionMessage =
      'Não foi possível conectar. Verifique sua internet e tente novamente.';

  static String _messageFor(AuthException error) {
    final code = error is AuthApiException ? error.code : null;
    final status = int.tryParse(error.statusCode ?? '');
    if (status == 429 || code == 'over_email_send_rate_limit') {
      return 'Muitas tentativas. Aguarde alguns minutos antes de pedir outro código.';
    }
    switch (code) {
      case 'otp_expired':
        return 'Este código expirou ou já foi usado. Solicite um novo código.';
      case 'invalid_otp':
      case 'invalid_credentials':
        return 'Código incorreto. Confira os números e tente novamente.';
      case 'email_address_invalid':
      case 'validation_failed':
        return 'Digite um endereço de e-mail válido.';
      case 'user_banned':
        return 'Esta conta está temporariamente bloqueada.';
      case 'email_provider_disabled':
        return 'O acesso por e-mail está temporariamente indisponível.';
    }
    if (error.message.toLowerCase().contains('invalid login credentials')) {
      return 'Código incorreto ou expirado. Solicite um novo código.';
    }
    return _connectionMessage;
  }
}
