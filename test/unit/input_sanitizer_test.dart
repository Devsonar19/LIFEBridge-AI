import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/core/utils/input_sanitizer.dart';

void main() {
  group('InputSanitizer', () {
    test(
      'removes control characters while preserving newlines and trims whitespace',
      () {
        const String dirty =
            '  Flood\x00 outside\x07 school\nSecond line\tindented  ';
        expect(
          InputSanitizer.sanitizeText(dirty),
          'Flood outside school\nSecond line\tindented',
        );
      },
    );

    test('truncates overly long payloads to maxTextLength', () {
      final String oversized = 'A' * 3000;
      final String sanitized = InputSanitizer.sanitizeText(oversized);
      expect(sanitized.length, InputSanitizer.maxTextLength);
    });
  });
}
