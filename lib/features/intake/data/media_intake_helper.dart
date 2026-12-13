import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/utils/image_compressor.dart';
import 'package:lifebridge_ai/core/utils/input_sanitizer.dart';

/// Result of picking and normalizing an image or audio attachment.
class PickedMediaResult {
  /// Creates a media payload with its MIME type or an optional error message.
  const PickedMediaResult({this.bytes, this.mimeType, this.errorMessage});

  /// Raw compressed or validated media bytes.
  final Uint8List? bytes;

  /// Canonical MIME type (e.g. `image/jpeg`, `audio/wav`).
  final String? mimeType;

  /// Localized user-facing error if validation or selection failed.
  final String? errorMessage;
}

/// Result of capturing device GPS coordinates.
class GpsCaptureResult {
  /// Creates a GPS capture result or localized error message.
  const GpsCaptureResult({this.latitude, this.longitude, this.errorMessage});

  /// Captured WGS84 latitude.
  final double? latitude;

  /// Captured WGS84 longitude.
  final double? longitude;

  /// Localized user-facing error if location services were unavailable.
  final String? errorMessage;
}

/// Encapsulates device media picking, compression, and GPS acquisition
/// outside UI widget classes.
class MediaIntakeHelper {
  /// Creates a helper with optional injectable [ImagePicker].
  MediaIntakeHelper({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  /// Picks an image from camera or gallery/file picker and compresses it to `<= 1024px` JPEG.
  Future<PickedMediaResult?> pickAndCompressImage(
    AppStrings strings, {
    ImageSource source = ImageSource.gallery,
  }) async {
    try {
      final XFile? file = await _imagePicker.pickImage(source: source);
      if (file == null) return null;
      final Uint8List raw = await file.readAsBytes();
      final Uint8List compressed = ImageCompressor.compressToJpeg(raw);
      return PickedMediaResult(bytes: compressed, mimeType: 'image/jpeg');
    } catch (_) {
      return PickedMediaResult(
        errorMessage: strings.isHindi
            ? 'फ़ोटो लोड नहीं हो सकी। कृपया दूसरी छवि चुनें।'
            : 'Could not read image. Please try another photo.',
      );
    }
  }

  /// Picks an audio file and enforces [InputSanitizer.maxAudioBytes] (`4 MB`).
  Future<PickedMediaResult?> pickAudioFile(AppStrings strings) async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.audio,
      );
      if (file == null) return null;
      final Uint8List bytes = await file.readAsBytes();
      if (bytes.isEmpty) return null;
      if (bytes.lengthInBytes > InputSanitizer.maxAudioBytes) {
        return PickedMediaResult(
          errorMessage: strings.isHindi
              ? 'ऑडियो फ़ाइल 4 MB से छोटी होनी चाहिए।'
              : 'Audio file must be under 4 MB.',
        );
      }
      final String ext = (file.extension ?? 'mp3').toLowerCase();
      return PickedMediaResult(
        bytes: bytes,
        mimeType: mimeForAudioExtension(ext),
      );
    } catch (_) {
      return PickedMediaResult(
        errorMessage: strings.isHindi
            ? 'ऑडियो फ़ाइल नहीं चुनी जा सकी।'
            : 'Unable to read selected audio file.',
      );
    }
  }

  /// Maps common audio file extensions to Gemini-supported MIME types.
  static String mimeForAudioExtension(String ext) {
    return switch (ext.toLowerCase()) {
      'wav' => 'audio/wav',
      'm4a' || 'mp4' => 'audio/mp4',
      'ogg' => 'audio/ogg',
      'webm' => 'audio/webm',
      _ => 'audio/mpeg',
    };
  }

  /// Requests permission and captures current GPS coordinates with a timeout.
  Future<GpsCaptureResult> captureCurrentLocation(AppStrings strings) async {
    try {
      final bool enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return GpsCaptureResult(
          errorMessage: strings.isHindi
              ? 'लोकेशन सेवा बंद है। आप टेक्स्ट में स्थान लिख सकते हैं।'
              : 'Location service is off. You can type your landmark instead.',
        );
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return GpsCaptureResult(
          errorMessage: strings.isHindi
              ? 'लोकेशन अनुमति अस्वीकृत — कृपया स्थान का नाम लिखें।'
              : 'Location permission denied — type your street or landmark.',
        );
      }
      final Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return GpsCaptureResult(latitude: pos.latitude, longitude: pos.longitude);
    } catch (_) {
      return GpsCaptureResult(
        errorMessage: strings.isHindi
            ? 'GPS प्राप्त नहीं हो सका। टेक्स्ट में लैंडमार्क लिखें।'
            : 'Could not capture GPS. Please mention your landmark in text.',
      );
    }
  }
}
