import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/widgets/coldsnap_logo.dart';
import '../../../core/widgets/main_navigation_shell.dart';
import '../data/auth_repository.dart';
import 'login_screen.dart';

/// AuthGate — controls app access based on Firebase Auth state.
///
/// Shows [LoginScreen] when no user is signed in,
/// and [MainNavigationShell] (the main app) when a user is authenticated.
///
/// Data flow:
///   FirebaseAuth.authStateChanges → StreamBuilder
///     ├─ null  → LoginScreen
///     └─ User  → MainNavigationShell
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Created once, so a rebuild (e.g. a theme change) does not restart it.
  late final Stream<User?> _authState = AuthRepository().authStateChanges;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authState,
      builder: (context, snapshot) {
        // While waiting for auth state to resolve
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SplashLoader();
        }

        // User not authenticated → show login
        if (!snapshot.hasData || snapshot.data == null) {
          return const LoginScreen();
        }

        // User authenticated → show main app
        return const MainNavigationShell();
      },
    );
  }
}

/// Simple branded loading spinner shown while resolving auth state.
class _SplashLoader extends StatelessWidget {
  const _SplashLoader();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ColdSnapLogo(),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
