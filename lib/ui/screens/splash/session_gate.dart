import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:profile_explorer/providers/auth_provider.dart';
import 'package:profile_explorer/ui/screens/auth/login_screen.dart';
import 'package:profile_explorer/ui/screens/users/users_screen.dart';
import 'package:profile_explorer/ui/widgets/state_views.dart';

class SessionGate extends StatelessWidget {
  const SessionGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select((AuthProvider p) => p.status);
    switch (status) {
      case AuthStatus.unknown:
        return const Scaffold(
          body: LoadingView(message: 'Checking session...'),
        );
      case AuthStatus.unauthenticated:
        return const LoginScreen();
      case AuthStatus.authenticated:
        return const UsersScreen();
    }
  }
}
