import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:profile_explorer/core/network/api_client.dart';
import 'package:profile_explorer/core/network/network_info.dart';
import 'package:profile_explorer/core/theme/app_theme.dart';
import 'package:profile_explorer/data/local/cache_store.dart';
import 'package:profile_explorer/data/local/secure_token_store.dart';
import 'package:profile_explorer/data/repositories/auth_repository.dart';
import 'package:profile_explorer/data/repositories/user_repository.dart';
import 'package:profile_explorer/providers/auth_provider.dart';
import 'package:profile_explorer/providers/connectivity_provider.dart';
import 'package:profile_explorer/providers/theme_provider.dart';
import 'package:profile_explorer/providers/users_provider.dart';
import 'package:profile_explorer/ui/screens/splash/session_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final cacheStore = CacheStore(prefs);
  final tokenStore = SecureTokenStore();
  final apiClient = ApiClient(tokenStore: tokenStore);
  final authRepository = AuthRepository(
    apiClient: apiClient,
    tokenStore: tokenStore,
    cacheStore: cacheStore,
  );
  final userRepository = UserRepository(
    apiClient: apiClient,
    cacheStore: cacheStore,
  );
  final usersProvider = UsersProvider(userRepository);
  final authProvider = AuthProvider(
    authRepository,
    onSessionCleared: usersProvider.clearSessionState,
  );
  apiClient.onSessionExpired = authProvider.forceLogout;

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: apiClient),
        Provider.value(value: authRepository),
        Provider.value(value: userRepository),
        Provider.value(value: cacheStore),
        ChangeNotifierProvider(create: (_) => ThemeProvider(cacheStore)),
        ChangeNotifierProvider(
          create: (_) => ConnectivityProvider(NetworkInfo()),
        ),
        ChangeNotifierProvider.value(value: authProvider..bootstrap()),
        ChangeNotifierProvider.value(value: usersProvider),
      ],
      child: const ProfileExplorerApp(),
    ),
  );
}

class ProfileExplorerApp extends StatelessWidget {
  const ProfileExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select((ThemeProvider p) => p.mode);

    return MaterialApp(
      title: 'Profile Explorer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const SessionGate(),
    );
  }
}
