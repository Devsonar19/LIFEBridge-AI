import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/utils/accessibility_helpers.dart';
import 'package:lifebridge_ai/core/utils/image_compressor.dart';
import 'package:lifebridge_ai/features/intake/data/demo_scenarios.dart';
import 'package:lifebridge_ai/features/intake/presentation/widgets/demo_scenario_strip.dart';
import 'package:lifebridge_ai/features/intake/presentation/widgets/multimodal_input_card.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';

/// Screen 1: Zero-login multimodal crisis intake matching the Stitch Design System.
class IntakeScreen extends StatefulWidget {
  const IntakeScreen({
    super.key,
    required this.strings,
    required this.localeCode,
  });

  final AppStrings strings;
  final String localeCode;

  @override
  State<IntakeScreen> createState() => _IntakeScreenState();
}

class _IntakeScreenState extends State<IntakeScreen> {
  final TextEditingController _textController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  Uint8List? _imageBytes;
  String? _imageMimeType;
  Uint8List? _audioBytes;
  String? _audioMimeType;
  int? _audioDurationSeconds;
  double? _latitude;
  double? _longitude;
  bool _isLocating = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (file == null) return;
      final Uint8List raw = await file.readAsBytes();
      final Uint8List compressed = ImageCompressor.compressToJpeg(raw);
      if (!mounted) return;
      setState(() {
        _imageBytes = compressed;
        _imageMimeType = 'image/jpeg';
      });
    } catch (_) {
      _showNotice(
        widget.strings.isHindi
            ? 'फ़ोटो लोड नहीं हो सकी। कृपया दूसरी छवि चुनें।'
            : 'Could not read image. Please try another photo.',
      );
    }
  }

  Future<void> _pickAudioFile() async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.audio,
      );
      if (file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      if (bytes.isEmpty) return;
      if (bytes.lengthInBytes > 4 * 1024 * 1024) {
        _showNotice(
          widget.strings.isHindi
              ? 'ऑडियो फ़ाइल 4 MB से छोटी होनी चाहिए।'
              : 'Audio file must be under 4 MB.',
        );
        return;
      }
      final String ext = (file.extension ?? 'mp3').toLowerCase();
      final String mime = switch (ext) {
        'wav' => 'audio/wav',
        'm4a' || 'mp4' => 'audio/mp4',
        'ogg' => 'audio/ogg',
        'webm' => 'audio/webm',
        _ => 'audio/mpeg',
      };
      if (!mounted) return;
      setState(() {
        _audioBytes = bytes;
        _audioMimeType = mime;
        _audioDurationSeconds = null;
      });
    } catch (_) {
      _showNotice(
        widget.strings.isHindi
            ? 'ऑडियो फ़ाइल नहीं चुनी जा सकी।'
            : 'Unable to read selected audio file.',
      );
    }
  }

  Future<void> _attachGps() async {
    setState(() => _isLocating = true);
    try {
      final bool enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _showNotice(
          widget.strings.isHindi
              ? 'लोकेशन सेवा बंद है। आप टेक्स्ट में स्थान लिख सकते हैं।'
              : 'Location service is off. You can type your landmark instead.',
        );
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showNotice(
          widget.strings.isHindi
              ? 'लोकेशन अनुमति अस्वीकृत — कृपया स्थान का नाम लिखें।'
              : 'Location permission denied — type your street or landmark.',
        );
        return;
      }
      final Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (!mounted) return;
      setState(() {
        _latitude = pos.latitude;
        _longitude = pos.longitude;
      });
    } catch (_) {
      _showNotice(
        widget.strings.isHindi
            ? 'GPS प्राप्त नहीं हो सका। टेक्स्ट में लैंडमार्क लिखें।'
            : 'Could not capture GPS. Please mention your landmark in text.',
      );
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  Future<void> _applyDemoScenario(DemoScenario scenario) async {
    try {
      final ByteData data = await rootBundle.load(scenario.imageAssetPath);
      final Uint8List bytes = data.buffer.asUint8List();
      if (!mounted) return;
      setState(() {
        _textController.text = scenario.promptText;
        _imageBytes = bytes;
        _imageMimeType = 'image/jpeg';
        _audioBytes = null;
        _audioMimeType = null;
        _audioDurationSeconds = null;
        _latitude = scenario.sampleLatitude;
        _longitude = scenario.sampleLongitude;
      });
      _showNotice(
        widget.strings.isHindi
            ? 'डेमो लोड किया गया: ${scenario.title(true)}'
            : 'Loaded demo: ${scenario.title(false)}',
      );
    } catch (_) {
      setState(() {
        _textController.text = scenario.promptText;
      });
    }
  }

  void _submitCrisis() {
    final CrisisInput input = CrisisInput(
      text: _textController.text,
      imageBytes: _imageBytes,
      imageMimeType: _imageMimeType,
      audioBytes: _audioBytes,
      audioMimeType: _audioMimeType,
      latitude: _latitude,
      longitude: _longitude,
      languageCode: widget.localeCode,
    );

    if (!input.hasAnyContent) {
      _showNotice(widget.strings.emptyInputWarning);
      return;
    }
    context.read<TriageBloc>().add(TriageSubmitted(input));
  }

  void _showNotice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isMobile = MediaQuery.sizeOf(context).width < 600;
    final String? gpsText = (_latitude != null && _longitude != null)
        ? '${_latitude!.toStringAsFixed(4)}°, ${_longitude!.toStringAsFixed(4)}°'
        : null;
    final Duration animDuration =
        effectiveAnimationDuration(context, const Duration(milliseconds: 220));

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        isMobile ? 14 : 36,
        20,
        36,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 896),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  widget.strings.heroTitle,
                  textAlign: TextAlign.center,
                  style: isMobile
                      ? textTheme.displaySmall?.copyWith(
                          fontSize: 28,
                          height: 1.21,
                          letterSpacing: widget.strings.isHindi ? 0 : -0.5,
                        )
                      : textTheme.displaySmall,
                ),
              ).animate().fadeIn(duration: animDuration),
              const SizedBox(height: 10),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Text(
                    widget.strings.heroSubtitle,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ),
              ),
              SizedBox(height: isMobile ? 24 : 32),
              MultimodalInputCard(
                strings: widget.strings,
                textController: _textController,
                imageBytes: _imageBytes,
                audioBytes: _audioBytes,
                audioDurationSeconds: _audioDurationSeconds,
                gpsCoordinates: gpsText,
                isLocatingGps: _isLocating,
                onPickImage: _pickImage,
                onRemoveImage: () => setState(() {
                  _imageBytes = null;
                  _imageMimeType = null;
                }),
                onAudioCaptured: (Uint8List wav, int duration) => setState(() {
                  _audioBytes = wav;
                  _audioMimeType = 'audio/wav';
                  _audioDurationSeconds = duration;
                }),
                onPickAudioFile: _pickAudioFile,
                onRemoveAudio: () => setState(() {
                  _audioBytes = null;
                  _audioMimeType = null;
                  _audioDurationSeconds = null;
                }),
                onAttachGps: _attachGps,
                onRemoveGps: () => setState(() {
                  _latitude = null;
                  _longitude = null;
                }),
                onAnalyze: _submitCrisis,
                onMessage: _showNotice,
              ).animate().fadeIn(duration: animDuration).slideY(
                    begin: 0.04,
                    duration: animDuration,
                  ),
              SizedBox(height: isMobile ? 28 : 36),
              DemoScenarioStrip(
                strings: widget.strings,
                onSelect: _applyDemoScenario,
              ),
              const SizedBox(height: 24),
              Text(
                widget.strings.safetyFooter,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(color: colors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
