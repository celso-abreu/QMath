import 'dart:async';

import 'package:flutter/foundation.dart';

@immutable
class AuthAccount {
  const AuthAccount({required this.email});

  final String email;

  @override
  bool operator ==(Object other) =>
      other is AuthAccount && other.email == email;

  @override
  int get hashCode => email.hashCode;
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  AuthAccount? get currentAccount;
  Stream<AuthAccount?> get accountChanges;

  Future<void> sendCode(String email);
  Future<void> verifyCode(String email, String code);
  Future<void> signOut();
}

/// App-facing authentication state, independent of the backend SDK.
class AuthService extends ChangeNotifier {
  AuthService(this._repository) : _account = _repository.currentAccount {
    _subscription = _repository.accountChanges.listen(_update);
  }

  final AuthRepository _repository;
  late final StreamSubscription<AuthAccount?> _subscription;
  AuthAccount? _account;

  AuthAccount? get account => _account;
  bool get isSignedIn => _account != null;

  Future<void> sendCode(String email) => _repository.sendCode(email);

  Future<void> verifyCode(String email, String code) async {
    await _repository.verifyCode(email, code);
    _update(_repository.currentAccount);
  }

  Future<void> signOut() => _repository.signOut();

  void _update(AuthAccount? account) {
    if (_account == account) return;
    _account = account;
    notifyListeners();
  }

  @override
  Future<void> dispose() async {
    await _subscription.cancel();
    super.dispose();
  }

  static String normalizeEmail(String value) => value.trim();

  static bool isValidEmail(String value) {
    final email = normalizeEmail(value);
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
  }
}
