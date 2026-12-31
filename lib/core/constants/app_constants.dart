/// App-wide constants
/// Keep API keys and configuration here
class AppConstants {
  /// Shown in Settings. Keep equal to `version` in pubspec.yaml
  /// (test/settings_test.dart checks this).
  static const String appVersion = '1.0.0';

  // Feature flags
  // true: try Gemini first, fall back to on-device ML Kit.
  // false: use only on-device ML Kit (offline, no quota).
  static const bool useAiOcr = true;

  // AI backend selection:
  // - true: Use Firebase AI (Vertex AI) - requires billing + App Check on Firebase
  // - false: Use Gemini Developer API via Firebase AI Logic - uses the
  //   Firebase project's own key (google-services.json), no billing needed
  static const bool useVertexAi = false;
}
