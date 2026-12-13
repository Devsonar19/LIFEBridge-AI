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

  /// Optional proxy endpoint (`--dart-define=GEMINI_PROXY_URL=...`) for
  /// server-side key injection in production web deployments.
  static const String geminiProxyUrl = String.fromEnvironment(
    'GEMINI_PROXY_URL',
  );

  /// Whether a non-empty Gemini API key or proxy endpoint is configured.
  static bool get hasApiKey =>
      geminiApiKey.trim().isNotEmpty || geminiProxyUrl.trim().isNotEmpty;
}
