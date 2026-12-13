import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/core/utils/wav_encoder.dart';

void main() {
  group('WavEncoder', () {
    test('prepends a valid 44-byte RIFF/WAVE PCM header', () {
      final Uint8List pcm = Uint8List.fromList(<int>[1, 2, 3, 4, 5, 6, 7, 8]);
      final Uint8List wav = WavEncoder.encodePcm16ToWav(pcm);

      expect(wav.lengthInBytes, 52);
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
      expect(String.fromCharCodes(wav.sublist(36, 40)), 'data');
      expect(wav.sublist(44), pcm);
    });
  });
}
