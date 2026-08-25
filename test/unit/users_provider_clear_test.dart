import 'package:flutter_test/flutter_test.dart';
import 'package:profile_explorer/core/network/api_client.dart';
import 'package:profile_explorer/data/local/cache_store.dart';
import 'package:profile_explorer/data/local/secure_token_store.dart';
import 'package:profile_explorer/data/models/user_profile.dart';
import 'package:profile_explorer/data/repositories/user_repository.dart';
import 'package:profile_explorer/providers/users_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('clearSessionState empties in-memory users and search', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cache = CacheStore(prefs);
    final repository = UserRepository(
      apiClient: ApiClient(tokenStore: MemoryTokenStore()),
      cacheStore: cache,
    );
    final provider = UsersProvider(repository);

    await cache.saveUsers(
      const UsersPage(
        users: [
          UserProfile(
            id: 1,
            firstName: 'A',
            lastName: 'User',
            email: 'a@example.com',
            phone: '',
            username: 'a',
            image: '',
            age: 20,
            gender: '',
            birthDate: '',
            bloodGroup: '',
            height: 0,
            weight: 0,
            eyeColor: '',
            hair: UserHair(color: '', type: ''),
            address: UserAddress(
              address: '',
              city: '',
              state: '',
              postalCode: '',
              country: '',
            ),
            company: UserCompany(name: '', title: '', department: ''),
            university: '',
          ),
        ],
        total: 1,
        skip: 0,
        limit: 20,
      ),
    );
    provider.hydrateFromCache();
    expect(provider.users, isNotEmpty);

    provider.setSearchQuery('jon');
    expect(provider.query, 'jon');
    expect(provider.isSearching, isTrue);

    provider.clearSessionState();

    expect(provider.users, isEmpty);
    expect(provider.query, isEmpty);
    expect(provider.error, isNull);
    expect(provider.actionError, isNull);
    expect(provider.isSearching, isFalse);
    expect(provider.loading, isFalse);
    expect(provider.loadingMore, isFalse);
  });
}
