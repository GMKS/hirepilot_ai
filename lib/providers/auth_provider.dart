import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;

  bool isLoading = false;
  String? errorMessage;

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(
      action: () => _authService.signIn(email: email, password: password),
    );
  }

  Future<bool> register({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(
      action: () => _authService.register(email: email, password: password),
    );
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  Future<bool> _runAuthAction({
    required Future<UserCredential> Function() action,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on FirebaseAuthException catch (error) {
      errorMessage = _mapError(error);
      return false;
    } catch (_) {
      errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _mapError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'That email is already registered.';
      case 'weak-password':
        return 'Choose a stronger password.';
      default:
        return error.message ?? 'Authentication failed.';
    }
  }
}
