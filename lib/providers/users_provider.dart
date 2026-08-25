import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:profile_explorer/core/constants/api_constants.dart';
import 'package:profile_explorer/core/errors/app_exception.dart';
import 'package:profile_explorer/data/models/user_profile.dart';
import 'package:profile_explorer/data/repositories/user_repository.dart';

class UsersProvider extends ChangeNotifier {
  UsersProvider(this._repository);

  final UserRepository _repository;

  final List<UserProfile> _users = [];
  List<UserProfile> _usersView = const [];
  List<UserProfile> _searchResults = const [];
  String _query = '';
  bool _loading = false;
  bool _loadingMore = false;
  bool _refreshing = false;
  String? _error;
  String? _actionError;
  int _total = 0;
  int _skip = 0;
  int _loadGeneration = 0;
  Timer? _debounce;

  /// Stable list identity for `context.select` — rebuilt only when `_users` mutates.
  List<UserProfile> get users =>
      _query.trim().isEmpty ? _usersView : _searchResults;
  String get query => _query;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get refreshing => _refreshing;
  String? get error => _error;
  String? get actionError => _actionError;
  bool get hasMore => _query.trim().isEmpty && _users.length < _total;
  bool get isSearching => _query.trim().isNotEmpty;

  void _replaceUsers(Iterable<UserProfile> next) {
    _users
      ..clear()
      ..addAll(next);
    _usersView = List.unmodifiable(_users);
  }

  void _appendUsers(Iterable<UserProfile> next) {
    _users.addAll(next);
    _usersView = List.unmodifiable(_users);
  }

  void clearActionError() {
    if (_actionError == null) {
      return;
    }
    _actionError = null;
    notifyListeners();
  }

  /// Clears in-memory directory/search state (logout / session expiry).
  void clearSessionState() {
    _debounce?.cancel();
    _debounce = null;
    _loadGeneration++;
    _users.clear();
    _usersView = const [];
    _searchResults = const [];
    _query = '';
    _loading = false;
    _loadingMore = false;
    _refreshing = false;
    _error = null;
    _actionError = null;
    _total = 0;
    _skip = 0;
    notifyListeners();
  }

  void hydrateFromCache() {
    final cached = _repository.cachedUsers();
    if (cached == null || cached.users.isEmpty) {
      return;
    }
    _replaceUsers(cached.users);
    _total = cached.total;
    _skip = cached.users.length;
    notifyListeners();
  }

  Future<void> loadInitial({bool forceNetwork = false}) async {
    final gen = ++_loadGeneration;
    if (!forceNetwork && _users.isEmpty) {
      hydrateFromCache();
    }
    if (_users.isEmpty) {
      _loading = true;
    }
    _error = null;
    _actionError = null;
    notifyListeners();

    try {
      final page = await _repository.fetchUsers(skip: 0);
      if (gen != _loadGeneration) {
        return;
      }
      _replaceUsers(page.users);
      _total = page.total;
      _skip = page.users.length;
      _error = null;
    } on AppException catch (error) {
      if (gen != _loadGeneration) {
        return;
      }
      if (_users.isEmpty) {
        _error = error.message;
      } else {
        _actionError = error.message;
      }
    } catch (_) {
      if (gen != _loadGeneration) {
        return;
      }
      if (_users.isEmpty) {
        _error = 'Could not load users.';
      } else {
        _actionError = 'Could not load users.';
      }
    } finally {
      if (gen == _loadGeneration) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> refresh() async {
    final gen = ++_loadGeneration;
    _refreshing = true;
    _error = null;
    _actionError = null;
    notifyListeners();
    try {
      if (_query.trim().isNotEmpty) {
        await _runSearch(_query.trim(), generation: gen);
      } else {
        final page = await _repository.fetchUsers(skip: 0);
        if (gen != _loadGeneration) {
          return;
        }
        _replaceUsers(page.users);
        _total = page.total;
        _skip = page.users.length;
        _error = null;
      }
    } on AppException catch (error) {
      if (gen != _loadGeneration) {
        return;
      }
      if (_users.isEmpty && _query.trim().isEmpty) {
        _error = error.message;
      } else {
        _actionError = error.message;
      }
    } catch (_) {
      if (gen != _loadGeneration) {
        return;
      }
      final message = 'Could not refresh users.';
      if (_users.isEmpty && _query.trim().isEmpty) {
        _error = message;
      } else {
        _actionError = message;
      }
    } finally {
      if (gen == _loadGeneration) {
        _refreshing = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (!hasMore || _loadingMore || _loading || _refreshing) {
      return;
    }
    final gen = _loadGeneration;
    _loadingMore = true;
    notifyListeners();
    try {
      final page = await _repository.fetchUsers(
        skip: _skip,
        limit: ApiConstants.pageSize,
      );
      if (gen != _loadGeneration) {
        return;
      }
      _appendUsers(page.users);
      _total = page.total;
      _skip = _users.length;
    } on AppException catch (error) {
      if (gen != _loadGeneration) {
        return;
      }
      _actionError = error.message;
    } catch (_) {
      if (gen != _loadGeneration) {
        return;
      }
      _actionError = 'Could not load more users.';
    } finally {
      if (gen == _loadGeneration) {
        _loadingMore = false;
        notifyListeners();
      }
    }
  }

  void setSearchQuery(String value) {
    _query = value;
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      _loadGeneration++;
      _searchResults = const [];
      _error = null;
      _actionError = null;
      notifyListeners();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _runSearch(value.trim());
    });
    notifyListeners();
  }

  Future<void> _runSearch(String q, {int? generation}) async {
    final gen = generation ?? ++_loadGeneration;
    _loading = true;
    _error = null;
    _actionError = null;
    notifyListeners();
    try {
      final page = await _repository.searchUsers(q);
      if (gen != _loadGeneration || _query.trim() != q) {
        return;
      }
      _searchResults = List.unmodifiable(page.users);
      _error = null;
    } on AppException catch (error) {
      if (gen != _loadGeneration || _query.trim() != q) {
        return;
      }
      _error = error.message;
      _searchResults = const [];
    } catch (_) {
      if (gen != _loadGeneration || _query.trim() != q) {
        return;
      }
      _error = 'Search failed.';
      _searchResults = const [];
    } finally {
      if (gen == _loadGeneration && _query.trim() == q) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
