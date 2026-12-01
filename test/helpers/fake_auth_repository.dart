import 'dart:async';

import 'package:qmath/services/auth_service.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthAccount? initialAccount}) : _account = initialAccount;

  final _controller = StreamController<AuthAccount?>.broadcast();
  final sentEmails = <String>[];
  final verifiedCodes = <String>[];
  AuthAccount? _account;
  AuthFailure? sendError;
  AuthFailure? verifyError;
  AuthFailure? signOutError;
  int signOutCalls = 0;

  @override
  AuthAccount? get currentAccount => _account;

  @override
  Stream<AuthAccount?> get accountChanges => _controller.stream;

  @override
  Future<void> sendCode(String email) async {
    sentEmails.add(email);
    final error = sendError;
    if (error != null) throw error;
  }

  @override
  Future<void> verifyCode(String email, String code) async {
    verifiedCodes.add(code);
    final error = verifyError;
    if (error != null) throw error;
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
