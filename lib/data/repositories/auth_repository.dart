import 'package:profile_explorer/core/constants/api_constants.dart';
import 'package:profile_explorer/core/network/api_client.dart';
import 'package:profile_explorer/data/local/cache_store.dart';
import 'package:profile_explorer/data/local/secure_token_store.dart';
import 'package:profile_explorer/data/models/auth_tokens.dart';
import 'package:profile_explorer/data/models/user_profile.dart';

class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required TokenStore tokenStore,
    required CacheStore cacheStore,
  }) : _api = apiClient,
       _tokens = tokenStore,
       _cache = cacheStore;

  final ApiClient _api;
  final TokenStore _tokens;
  final CacheStore _cache;

  Future<bool> hasSession() async {
    final tokens = await _tokens.read();
    return tokens != null && tokens.isValid;
  }

  Future<UserProfile> login({
    required String username,
    required String password,
  }) async {
    final body = <String, dynamic>{
      'username': username.trim(),
      'password': password,
    };
    final expires = ApiConstants.loginExpiresInMins;
    if (expires != null) {
      body['expiresInMins'] = expires;
    }

    final json = await _api.postJson(ApiConstants.login, body: body);
    final tokens = AuthTokens.fromJson(json);
    if (!tokens.isValid) {
      throw Exception('Login response missing tokens.');
    }
    await _tokens.save(tokens);

    // Login payload is partial; fetch full profile for cache/session.
    final me = await currentUser();
    await _cache.saveMe(me);
    return me;
  }

  Future<UserProfile> currentUser() async {
    final json = await _api.getJson(ApiConstants.me, auth: true);
    final me = UserProfile.fromJson(json);
    await _cache.saveMe(me);
    return me;
  }

  UserProfile? cachedMe() => _cache.readMe();

  Future<void> logout() async {
    await _tokens.clear();
    await _cache.clearSessionCache();
  }
}
