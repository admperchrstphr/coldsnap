import 'dart:async';

import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/coldsnap_logo.dart';
import '../../auth/presentation/auth_gate.dart';

/// Splash screen: shows the ColdSnap logo briefly on launch, then hands over
/// to [AuthGate], which decides between Login and the main app.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Duration _visibleFor = Duration(milliseconds: 1100);
  static const Duration _entrance = Duration(milliseconds: 450);

  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_visibleFor, () {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const AuthGate()));
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Respect the phone's "remove animations" accessibility setting.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
          duration: _entrance,
          curve: Curves.easeOutCubic,
          builder: (context, progress, child) => Opacity(
            opacity: progress,
            child: Transform.scale(scale: 0.92 + 0.08 * progress, child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ColdSnapLogo(size: 112),
              const SizedBox(height: 24),
              Text(
                'ColdSnap',
                style: AppTextStyles.pageTitle.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ice cream inventory and shipments',
                style: AppTextStyles.friendlyAccent.copyWith(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
