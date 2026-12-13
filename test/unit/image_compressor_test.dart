import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lifebridge_ai/core/utils/image_compressor.dart';

void main() {
  group('ImageCompressor', () {
    test('resizes oversized images so longest side is at most 1024px', () {
      final img.Image large = img.Image(width: 2048, height: 1536);
      img.fill(large, color: img.ColorRgb8(37, 99, 235));
      final Uint8List rawPng = Uint8List.fromList(img.encodePng(large));

      final Uint8List compressed = ImageCompressor.compressToJpeg(rawPng);
      final img.Image? decoded = img.decodeImage(compressed);

      expect(decoded, isNotNull);
      expect(decoded!.width, lessThanOrEqualTo(1024));
      expect(decoded.height, lessThanOrEqualTo(1024));
      expect(compressed[0], 0xFF);
      expect(compressed[1], 0xD8);
    });
  });
}
