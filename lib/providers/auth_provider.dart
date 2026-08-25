import 'package:flutter/foundation.dart';
import 'package:profile_explorer/core/errors/app_exception.dart';
import 'package:profile_explorer/data/models/user_profile.dart';
import 'package:profile_explorer/data/repositories/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository, {this.onSessionCleared});

  final AuthRepository _repository;

  /// Clears in-memory providers (e.g. users directory) after logout / expiry.
  final VoidCallback? onSessionCleared;

  AuthStatus _status = AuthStatus.unknown;
  UserProfile? _user;
  bool _busy = false;
  String? _error;

  AuthStatus get status => _status;
  UserProfile? get user => _user;
  bool get busy => _busy;
  String? get error => _error;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> bootstrap() async {
    _status = AuthStatus.unknown;
    notifyListeners();

    final hasSession = await _repository.hasSession();
    if (!hasSession) {
      _status = AuthStatus.unauthenticated;
      _user = null;
      notifyListeners();
      return;
    }

    _user = _repository.cachedMe();
    _status = AuthStatus.authenticated;
    notifyListeners();

    try {
      _user = await _repository.currentUser();
      _error = null;
      notifyListeners();
    } on AppException catch (error) {
      if (error.statusCode == 401) {
        await logout();
        return;
      }
      // Keep cached session if network fails.
      _error = error.message;
      notifyListeners();
    } catch (error) {
      _error = error.toString();
      notifyListeners();
    }
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repository.login(username: username, password: password);
      _status = AuthStatus.authenticated;
      _busy = false;
      notifyListeners();
      return true;
    } on AppException catch (error) {
      _busy = false;
      _status = AuthStatus.unauthenticated;
      _error = error.message;
      notifyListeners();
      return false;
    } catch (error) {
      _busy = false;
      _status = AuthStatus.unauthenticated;
      _error = 'Unable to sign in. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    onSessionCleared?.call();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    if (_error == null) {
      return;
    }
    _error = null;
    notifyListeners();
  }

  /// Called by ApiClient when refresh fails.
  Future<void> forceLogout() => logout();
}
