import 'dart:typed_data';
import 'package:equatable/equatable.dart';

/// Multimodal user crisis submission sent to the triage pipeline.
class CrisisInput extends Equatable {
  const CrisisInput({
    this.text = '',
    this.imageBytes,
    this.imageMimeType,
    this.audioBytes,
    this.audioMimeType,
    this.latitude,
    this.longitude,
    this.languageCode = 'en',
    this.clarifications = const <String>[],
  });

  final String text;
  final Uint8List? imageBytes;
  final String? imageMimeType;
  final Uint8List? audioBytes;
  final String? audioMimeType;
  final double? latitude;
  final double? longitude;
  final String languageCode;
  final List<String> clarifications;

  bool get hasImage => imageBytes != null && imageBytes!.isNotEmpty;
  bool get hasAudio => audioBytes != null && audioBytes!.isNotEmpty;
  bool get hasGps => latitude != null && longitude != null;
  bool get hasAnyContent => text.trim().isNotEmpty || hasImage || hasAudio;

  String? get formattedGps => hasGps
      ? '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}'
      : null;

  CrisisInput copyWith({
    String? text,
    Uint8List? imageBytes,
    String? imageMimeType,
    Uint8List? audioBytes,
    String? audioMimeType,
    double? latitude,
    double? longitude,
    String? languageCode,
    List<String>? clarifications,
    bool clearImage = false,
    bool clearAudio = false,
    bool clearGps = false,
  }) {
    return CrisisInput(
      text: text ?? this.text,
      imageBytes: clearImage ? null : (imageBytes ?? this.imageBytes),
      imageMimeType: clearImage ? null : (imageMimeType ?? this.imageMimeType),
      audioBytes: clearAudio ? null : (audioBytes ?? this.audioBytes),
      audioMimeType: clearAudio ? null : (audioMimeType ?? this.audioMimeType),
      latitude: clearGps ? null : (latitude ?? this.latitude),
      longitude: clearGps ? null : (longitude ?? this.longitude),
      languageCode: languageCode ?? this.languageCode,
      clarifications: clarifications ?? this.clarifications,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        text,
        imageBytes?.length,
        imageMimeType,
        audioBytes?.length,
        audioMimeType,
        latitude,
        longitude,
        languageCode,
        clarifications,
      ];
}
