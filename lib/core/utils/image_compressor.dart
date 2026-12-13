import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// Pure-Dart client-side image resizer and JPEG compressor safe for Web & Mobile.
class ImageCompressor {
  const ImageCompressor._();

  /// Resizes [rawBytes] so its longest side is at most [maxDimension] (1024px)
  /// and encodes as JPEG with [quality] (default 78).
  static Uint8List compressToJpeg(
    Uint8List rawBytes, {
    int maxDimension = 1024,
    int quality = 78,
  }) {
    final img.Image? decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      return rawBytes;
    }

    img.Image resized = decoded;
    if (decoded.width > maxDimension || decoded.height > maxDimension) {
      if (decoded.width >= decoded.height) {
        resized = img.copyResize(decoded, width: maxDimension);
      } else {
        resized = img.copyResize(decoded, height: maxDimension);
      }
    }

    final Uint8List encoded =
        Uint8List.fromList(img.encodeJpg(resized, quality: quality));
    return encoded.lengthInBytes < rawBytes.lengthInBytes ? encoded : rawBytes;
  }
}
