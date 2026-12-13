/// Compile-time environment configuration injected via `--dart-define`.
class EnvConfig {
  EnvConfig._();

  /// Gemini API key passed with `--dart-define=GEMINI_API_KEY=...`.
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

  /// Gemini multimodal model ID passed with `--dart-define=GEMINI_MODEL=...`.
  static const String geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-2.5-flash',
  );

  /// Whether a non-empty Gemini API key is configured.
  static bool get hasApiKey => geminiApiKey.trim().isNotEmpty;
}
