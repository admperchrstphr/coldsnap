import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/splash/presentation/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase with the generated platform configuration
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize App Check for security (required for Firebase AI / Vertex AI)
  // Debug builds use the debug provider, which only works on phones whose
  // token is registered in the Firebase console. Release builds must use
  // Play Integrity / DeviceCheck, or AI scanning fails on every other phone.
  // A failure here (e.g. phone without Google Play services) must not stop
  // the app from opening, so it is caught and logged.
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
      providerApple: kDebugMode
          ? const AppleDebugProvider()
          : const AppleDeviceCheckProvider(),
    );
  } catch (e) {
    debugPrint('App Check activation failed: $e');
  }

  // Initialize theme controller (singleton)
  final themeController = ThemeController.instance;
  await themeController.init();

  runApp(ColdSnapApp(themeController: themeController));
}

/// Main application widget
class ColdSnapApp extends StatelessWidget {
  final ThemeController themeController;

  const ColdSnapApp({super.key, required this.themeController});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'ColdSnap',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}
