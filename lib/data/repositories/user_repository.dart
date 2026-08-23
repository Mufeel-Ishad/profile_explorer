import 'package:profile_explorer/core/constants/api_constants.dart';
import 'package:profile_explorer/core/network/api_client.dart';
import 'package:profile_explorer/data/local/cache_store.dart';
import 'package:profile_explorer/data/models/user_post.dart';
import 'package:profile_explorer/data/models/user_profile.dart';

class UserRepository {
  UserRepository({required ApiClient apiClient, required CacheStore cacheStore})
    : _api = apiClient,
      _cache = cacheStore;

  final ApiClient _api;
  final CacheStore _cache;

  UsersPage? cachedUsers() => _cache.readUsers();

  Future<UsersPage> fetchUsers({required int skip, int? limit}) async {
    final pageLimit = limit ?? ApiConstants.pageSize;
    final json = await _api.getJson(
      ApiConstants.users,
      query: {'limit': '$pageLimit', 'skip': '$skip'},
      auth: true,
    );
    final page = UsersPage.fromJson(json);
    if (skip == 0) {
      await _cache.saveUsers(page);
    }
    return page;
  }

  Future<UsersPage> searchUsers(String query) async {
    final json = await _api.getJson(
      ApiConstants.usersSearch,
      query: {'q': query},
      auth: true,
    );
    return UsersPage.fromJson(json);
  }

  Future<UserProfile> fetchUser(int id) async {
    final json = await _api.getJson('${ApiConstants.users}/$id', auth: true);
    return UserProfile.fromJson(json);
  }

  Future<UserProfile> updateUser({
    required int id,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    final json = await _api.patchJson(
      '${ApiConstants.users}/$id',
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
      },
    );
    return UserProfile.fromJson(json);
  }

  Future<List<UserPost>> fetchUserPosts(int userId) async {
    // Exam endpoint shape; DummyJSON also supports /users/{id}/posts.
    final json = await _api.getJson('/posts/user/$userId', auth: true);
    final raw = json['posts'] as List<dynamic>? ?? const [];
    return raw
        .map((item) => UserPost.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
