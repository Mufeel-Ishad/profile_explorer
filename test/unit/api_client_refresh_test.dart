import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:profile_explorer/core/network/api_client.dart';
import 'package:profile_explorer/data/local/secure_token_store.dart';
import 'package:profile_explorer/data/models/auth_tokens.dart';

void main() {
  test(
    'ApiClient refreshes on 401 and retries original request once',
    () async {
      var usersCalls = 0;
      var refreshCalls = 0;
      final tokenStore = MemoryTokenStore();
      await tokenStore.save(
        const AuthTokens(
          accessToken: 'old-access',
          refreshToken: 'old-refresh',
        ),
      );

      final client = ApiClient(
        tokenStore: tokenStore,
        httpClient: MockClient((request) async {
          if (request.url.path.endsWith('/auth/refresh')) {
            refreshCalls += 1;
            expect(jsonDecode(request.body)['refreshToken'], 'old-refresh');
            return http.Response(
              jsonEncode({
                'accessToken': 'new-access',
                'refreshToken': 'new-refresh',
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          if (request.url.path.endsWith('/users')) {
            usersCalls += 1;
            final auth = request.headers['Authorization'];
            if (auth == 'Bearer old-access') {
              return http.Response('{"message":"Token Expired"}', 401);
            }
            expect(auth, 'Bearer new-access');
            return http.Response(
              jsonEncode({'users': [], 'total': 0, 'skip': 0, 'limit': 20}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          return http.Response('not found', 404);
        }),
      );

      final json = await client.getJson('/users', auth: true);
      expect(json['total'], 0);
      expect(usersCalls, 2);
      expect(refreshCalls, 1);

      final saved = await tokenStore.read();
      expect(saved?.accessToken, 'new-access');
      expect(saved?.refreshToken, 'new-refresh');
    },
  );
}
