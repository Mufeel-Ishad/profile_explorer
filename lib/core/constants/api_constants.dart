class ApiConstants {
  static const baseUrl = 'https://dummyjson.com';
  static const login = '/auth/login';
  static const refresh = '/auth/refresh';
  static const me = '/auth/me';
  static const users = '/users';
  static const usersSearch = '/users/search';
  static const pageSize = 20;

  /// Final submitted builds should leave this null (API default expiry).
  /// Set to 1 locally when proving silent refresh.
  static const int? loginExpiresInMins = null;
}
