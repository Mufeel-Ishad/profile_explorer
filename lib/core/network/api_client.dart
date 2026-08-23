import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:profile_explorer/core/constants/api_constants.dart';
import 'package:profile_explorer/core/errors/app_exception.dart';
import 'package:profile_explorer/data/local/secure_token_store.dart';
import 'package:profile_explorer/data/models/auth_tokens.dart';

typedef SessionExpiredCallback = FutureOr<void> Function();

class ApiClient {
  ApiClient({
    required TokenStore tokenStore,
    http.Client? httpClient,
    this.onSessionExpired,
  }) : _tokenStore = tokenStore,
       _http = httpClient ?? http.Client();

  final TokenStore _tokenStore;
  final http.Client _http;
  SessionExpiredCallback? onSessionExpired;

  Future<void>? _refreshInFlight;

  Uri _uri(String path, [Map<String, String>? query]) {
    return Uri.parse(
      '${ApiConstants.baseUrl}$path',
    ).replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? query,
    bool auth = true,
  }) {
    return _sendJson(() async {
      final headers = await _headers(auth: auth);
      return _http.get(_uri(path, query), headers: headers);
    }, auth: auth);
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) {
    return _sendJson(() async {
      final headers = await _headers(auth: auth, jsonBody: true);
      return _http.post(
        _uri(path),
        headers: headers,
        body: body == null ? null : jsonEncode(body),
      );
    }, auth: auth);
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    required Map<String, dynamic> body,
    bool auth = true,
  }) {
    return _sendJson(() async {
      final headers = await _headers(auth: auth, jsonBody: true);
      return _http.patch(_uri(path), headers: headers, body: jsonEncode(body));
    }, auth: auth);
  }

  Future<Map<String, String>> _headers({
    required bool auth,
    bool jsonBody = false,
  }) async {
    final headers = <String, String>{
      if (jsonBody) 'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final tokens = await _tokenStore.read();
      if (tokens == null || !tokens.isValid) {
        throw const AppException('Not authenticated.', statusCode: 401);
      }
      headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    }
    return headers;
  }

  Future<Map<String, dynamic>> _sendJson(
    Future<http.Response> Function() request, {
    required bool auth,
  }) async {
    try {
      var response = await request();
      if (auth && response.statusCode == 401) {
        final refreshed = await _refreshTokens();
        if (!refreshed) {
          await onSessionExpired?.call();
          throw const AppException(
            'Session expired. Please sign in again.',
            statusCode: 401,
          );
        }
        response = await request();
      }
      return _decode(response);
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw const AppException('Request timed out. Check your connection.');
    } catch (error) {
      if (error is http.ClientException) {
        throw AppException(
          'Network error. Check your connection.',
          cause: error,
        );
      }
      throw AppException('Unexpected network error.', cause: error);
    }
  }

  Future<bool> _refreshTokens() async {
    if (_refreshInFlight != null) {
      try {
        await _refreshInFlight;
        return true;
      } catch (_) {
        return false;
      }
    }

    final completer = Completer<void>();
    _refreshInFlight = completer.future;
    try {
      final existing = await _tokenStore.read();
      if (existing == null || existing.refreshToken.isEmpty) {
        throw const AppException('Missing refresh token.', statusCode: 401);
      }

      final response = await _http.post(
        _uri(ApiConstants.refresh),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'refreshToken': existing.refreshToken}),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AppException(
          'Unable to refresh session.',
          statusCode: response.statusCode,
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final tokens = AuthTokens.fromJson(json);
      if (!tokens.isValid) {
        throw const AppException('Refresh response missing tokens.');
      }
      await _tokenStore.save(tokens);
      completer.complete();
      return true;
    } catch (error) {
      completer.completeError(error);
      await _tokenStore.clear();
      return false;
    } finally {
      _refreshInFlight = null;
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> json;
    try {
      final decoded = jsonDecode(response.body);
      json = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'data': decoded};
    } catch (_) {
      throw AppException(
        'Invalid server response (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json;
    }

    final message =
        json['message']?.toString() ??
        json['error']?.toString() ??
        'Request failed (${response.statusCode}).';
    throw AppException(message, statusCode: response.statusCode);
  }

  void dispose() => _http.close();
}
