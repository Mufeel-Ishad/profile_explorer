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
  List<UserProfile> _searchResults = const [];
  String _query = '';
  bool _loading = false;
  bool _loadingMore = false;
  bool _refreshing = false;
  String? _error;
  int _total = 0;
  int _skip = 0;
  Timer? _debounce;

  List<UserProfile> get users =>
      _query.trim().isEmpty ? List.unmodifiable(_users) : _searchResults;
  String get query => _query;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get refreshing => _refreshing;
  String? get error => _error;
  bool get hasMore => _query.trim().isEmpty && _users.length < _total;
  bool get isSearching => _query.trim().isNotEmpty;

  void hydrateFromCache() {
    final cached = _repository.cachedUsers();
    if (cached == null || cached.users.isEmpty) {
      return;
    }
    _users
      ..clear()
      ..addAll(cached.users);
    _total = cached.total;
    _skip = cached.users.length;
    notifyListeners();
  }

  Future<void> loadInitial({bool forceNetwork = false}) async {
    if (!forceNetwork && _users.isEmpty) {
      hydrateFromCache();
    }
    if (_users.isEmpty) {
      _loading = true;
    }
    _error = null;
    notifyListeners();

    try {
      final page = await _repository.fetchUsers(skip: 0);
      _users
        ..clear()
        ..addAll(page.users);
      _total = page.total;
      _skip = page.users.length;
      _error = null;
    } on AppException catch (error) {
      if (_users.isEmpty) {
        _error = error.message;
      }
    } catch (_) {
      if (_users.isEmpty) {
        _error = 'Could not load users.';
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    _refreshing = true;
    _error = null;
    notifyListeners();
    try {
      if (_query.trim().isNotEmpty) {
        await _runSearch(_query.trim());
      } else {
        final page = await _repository.fetchUsers(skip: 0);
        _users
          ..clear()
          ..addAll(page.users);
        _total = page.total;
        _skip = page.users.length;
      }
      _error = null;
    } on AppException catch (error) {
      _error = error.message;
    } catch (_) {
      _error = 'Could not refresh users.';
    } finally {
      _refreshing = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (!hasMore || _loadingMore || _loading || _refreshing) {
      return;
    }
    _loadingMore = true;
    notifyListeners();
    try {
      final page = await _repository.fetchUsers(
        skip: _skip,
        limit: ApiConstants.pageSize,
      );
      _users.addAll(page.users);
      _total = page.total;
      _skip = _users.length;
    } on AppException catch (error) {
      _error = error.message;
    } catch (_) {
      _error = 'Could not load more users.';
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    _query = value;
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      _searchResults = const [];
      _error = null;
      notifyListeners();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _runSearch(value.trim());
    });
    notifyListeners();
  }

  Future<void> _runSearch(String q) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _repository.searchUsers(q);
      if (_query.trim() != q) {
        return;
      }
      _searchResults = List.unmodifiable(page.users);
      _error = null;
    } on AppException catch (error) {
      if (_query.trim() == q) {
        _error = error.message;
        _searchResults = const [];
      }
    } catch (_) {
      if (_query.trim() == q) {
        _error = 'Search failed.';
        _searchResults = const [];
      }
    } finally {
      if (_query.trim() == q) {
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
