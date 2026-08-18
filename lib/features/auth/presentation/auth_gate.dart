import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/app_colors.dart';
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
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepository = AuthRepository();

    return StreamBuilder<User?>(
      stream: authRepository.authStateChanges,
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
    return Scaffold(
      backgroundColor: AppColors.softLavenderBackground,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/coldsnap.png',
              width: 100,
              height: 100,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: AppColors.primaryLavender),
          ],
        ),
      ),
    );
  }
}
