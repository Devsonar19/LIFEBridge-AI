/// Sanitizes and bounds user crisis text before multimodal API transmission.
class InputSanitizer {
  const InputSanitizer._();

  static const int maxTextLength = 2500;
  static const int maxImageBytes = 2 * 1024 * 1024;
  static const int maxAudioBytes = 4 * 1024 * 1024;

  /// Removes unsafe control characters (preserving newlines/tabs) and caps length.
  static String sanitizeText(String raw, {int maxLength = maxTextLength}) {
    final String cleaned = raw
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
        .trim();
    if (cleaned.length <= maxLength) {
      return cleaned;
    }
    return cleaned.substring(0, maxLength);
  }
}
