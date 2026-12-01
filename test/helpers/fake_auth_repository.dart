import 'dart:async';

import 'package:qmath/services/auth_service.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthAccount? initialAccount}) : _account = initialAccount;

  final _controller = StreamController<AuthAccount?>.broadcast();
  final sentEmails = <String>[];
  AuthAccount? _account;
  AuthFailure? sendError;
  AuthFailure? signOutError;
  int signOutCalls = 0;

  @override
  AuthAccount? get currentAccount => _account;

  @override
  Stream<AuthAccount?> get accountChanges => _controller.stream;

  @override
  Future<void> sendLink(String email) async {
    sentEmails.add(email);
    final error = sendError;
    if (error != null) throw error;
  }

  void completeSignIn([String email = 'jogador@qmath.app']) {
    _setAccount(AuthAccount(email: email));
  }

  @override
  Future<void> signOut() async {
    signOutCalls += 1;
    final error = signOutError;
    if (error != null) throw error;
    _setAccount(null);
  }

  void _setAccount(AuthAccount? account) {
    _account = account;
    _controller.add(account);
  }

  Future<void> dispose() => _controller.close();
}
