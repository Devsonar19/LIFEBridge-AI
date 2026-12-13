import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/features/intake/data/media_intake_helper.dart';
import 'package:mocktail/mocktail.dart';

class _MockImagePicker extends Mock implements ImagePicker {}

void main() {
  setUpAll(() {
    registerFallbackValue(ImageSource.gallery);
  });

  group('MediaIntakeHelper', () {
    test('maps audio file extensions to expected Gemini MIME types', () {
      expect(MediaIntakeHelper.mimeForAudioExtension('wav'), 'audio/wav');
      expect(MediaIntakeHelper.mimeForAudioExtension('WAV'), 'audio/wav');
      expect(MediaIntakeHelper.mimeForAudioExtension('m4a'), 'audio/mp4');
      expect(MediaIntakeHelper.mimeForAudioExtension('mp4'), 'audio/mp4');
      expect(MediaIntakeHelper.mimeForAudioExtension('ogg'), 'audio/ogg');
      expect(MediaIntakeHelper.mimeForAudioExtension('webm'), 'audio/webm');
      expect(MediaIntakeHelper.mimeForAudioExtension('mp3'), 'audio/mpeg');
      expect(MediaIntakeHelper.mimeForAudioExtension('aac'), 'audio/mpeg');
    });

    test('returns null when image picker is cancelled by user', () async {
      final _MockImagePicker picker = _MockImagePicker();
      when(
        () => picker.pickImage(source: ImageSource.gallery),
      ).thenAnswer((_) async => null);

      final MediaIntakeHelper helper = MediaIntakeHelper(imagePicker: picker);
      final PickedMediaResult? result = await helper.pickAndCompressImage(
        AppStrings.ofLocale('en'),
      );

      expect(result, isNull);
    });

    test('compresses picked image bytes into JPEG payload', () async {
      final _MockImagePicker picker = _MockImagePicker();
      final img.Image rawImage = img.Image(width: 64, height: 64);
      img.fill(rawImage, color: img.ColorRgb8(239, 68, 68));
      final Uint8List pngBytes = Uint8List.fromList(img.encodePng(rawImage));
      final XFile picked = XFile.fromData(pngBytes, name: 'crisis.png');

      when(
        () => picker.pickImage(source: ImageSource.gallery),
      ).thenAnswer((_) async => picked);

      final MediaIntakeHelper helper = MediaIntakeHelper(imagePicker: picker);
      final PickedMediaResult? result = await helper.pickAndCompressImage(
        AppStrings.ofLocale('en'),
      );

      expect(result, isNotNull);
      expect(result!.errorMessage, isNull);
      expect(result.mimeType, 'image/jpeg');
      expect(result.bytes, isNotNull);
      expect(result.bytes![0], 0xFF);
      expect(result.bytes![1], 0xD8);
    });

    test('returns localized error notice when image picker throws', () async {
      final _MockImagePicker picker = _MockImagePicker();
      when(
        () => picker.pickImage(source: ImageSource.gallery),
      ).thenThrow(Exception('camera permission error'));

      final MediaIntakeHelper helper = MediaIntakeHelper(imagePicker: picker);
      final PickedMediaResult? result = await helper.pickAndCompressImage(
        AppStrings.ofLocale('hi'),
      );

      expect(result, isNotNull);
      expect(result!.errorMessage, contains('फ़ोटो'));
      expect(result.bytes, isNull);
    });
  });
}
