/// App-wide constants
/// Keep API keys and configuration here
class AppConstants {
  // Google Gemini API Key (for Google AI Studio / Gemini Developer API)
  // Get yours from: https://aistudio.google.com/apikey
  // Used when useVertexAi = false
  static const String geminiApiKey =
      '[REDACTED]';

  // Feature flags
  static const bool useAiOcr = true; // Set to false to use ML Kit fallback

  // AI backend selection:
  // - true: Use Firebase AI (Vertex AI) - requires billing + App Check on Firebase
  // - false: Use Google AI Studio (Gemini API) - uses API key above, no billing needed
  static const bool useVertexAi = false;
}
