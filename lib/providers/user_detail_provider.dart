import 'package:flutter/foundation.dart';
import 'package:profile_explorer/core/errors/app_exception.dart';
import 'package:profile_explorer/data/models/user_post.dart';
import 'package:profile_explorer/data/models/user_profile.dart';
import 'package:profile_explorer/data/repositories/user_repository.dart';

class UserDetailProvider extends ChangeNotifier {
  UserDetailProvider(this._repository);

  final UserRepository _repository;

  UserProfile? _profile;
  bool _profileLoading = false;
  String? _profileError;

  List<UserPost> _posts = const [];
  bool _postsLoading = false;
  String? _postsError;

  bool _saving = false;
  String? _saveError;
  String? _saveSuccess;

  UserProfile? get profile => _profile;
  bool get profileLoading => _profileLoading;
  String? get profileError => _profileError;

  List<UserPost> get posts => _posts;
  bool get postsLoading => _postsLoading;
  String? get postsError => _postsError;

  bool get saving => _saving;
  String? get saveError => _saveError;
  String? get saveSuccess => _saveSuccess;

  Future<void> load(int userId) async {
    await Future.wait([loadProfile(userId), loadPosts(userId)]);
  }

  Future<void> loadProfile(int userId) async {
    _profileLoading = true;
    _profileError = null;
    notifyListeners();
    try {
      _profile = await _repository.fetchUser(userId);
      _profileError = null;
    } on AppException catch (error) {
      _profileError = error.message;
    } catch (_) {
      _profileError = 'Could not load profile.';
    } finally {
      _profileLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPosts(int userId) async {
    _postsLoading = true;
    _postsError = null;
    notifyListeners();
    try {
      _posts = List.unmodifiable(await _repository.fetchUserPosts(userId));
      _postsError = null;
    } on AppException catch (error) {
      _postsError = error.message;
      _posts = const [];
    } catch (_) {
      _postsError = 'Could not load posts.';
      _posts = const [];
    } finally {
      _postsLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveEdits({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    final current = _profile;
    if (current == null) {
      return false;
    }
    _saving = true;
    _saveError = null;
    _saveSuccess = null;
    notifyListeners();
    try {
      final updated = await _repository.updateUser(
        id: current.id,
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        email: email.trim(),
        phone: phone.trim(),
      );
      _profile = updated;
      _saveSuccess =
          'Profile updated (DummyJSON echo — not persisted server-side).';
      _saving = false;
      notifyListeners();
      return true;
    } on AppException catch (error) {
      _saveError = error.message;
      _saving = false;
      notifyListeners();
      return false;
    } catch (_) {
      _saveError = 'Could not update profile.';
      _saving = false;
      notifyListeners();
      return false;
    }
  }

  void clearSaveFeedback() {
    _saveError = null;
    _saveSuccess = null;
  }
}
