import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  AuthAccount? get currentAccount => _accountFrom(_client.auth.currentUser);

  @override
  Stream<AuthAccount?> get accountChanges => _client.auth.onAuthStateChange.map(
    (state) => _accountFrom(state.session?.user),
  );

  @override
  Future<void> sendLink(String email) async {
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
      return 'Muitas tentativas. Aguarde alguns minutos antes de pedir outro link.';
    }
    switch (code) {
      case 'email_address_invalid':
      case 'validation_failed':
        return 'Digite um endereço de e-mail válido.';
      case 'user_banned':
        return 'Esta conta está temporariamente bloqueada.';
      case 'email_provider_disabled':
        return 'O acesso por e-mail está temporariamente indisponível.';
    }
    return _connectionMessage;
  }
}
