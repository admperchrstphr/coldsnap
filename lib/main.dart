import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/scan_receipt/data/ocr_service.dart';
import 'features/splash/presentation/splash_screen.dart';

final OcrService ocrService = OcrService();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase with the generated platform configuration
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize App Check for security (required for Firebase AI / Vertex AI)
  // Note: For development, use the debug provider. For production, use
  // Play Integrity (Android) and DeviceCheck/App Attest (iOS)
  await FirebaseAppCheck.instance.activate(
    providerAndroid: const AndroidDebugProvider(),
    providerApple: const AppleDebugProvider(),
  );

  // Initialize OCR service (Google AI Studio or Vertex AI based on AppConstants)
  ocrService.initialize();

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
