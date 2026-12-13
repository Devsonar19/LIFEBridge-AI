import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/utils/wav_encoder.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:record/record.dart';

/// Captures microphone audio as PCM16 stream -> WAV bytes (Web + Mobile safe),
/// with automatic 60-second safety cap and graceful permission fallback.
class VoiceRecorderButton extends StatefulWidget {
  const VoiceRecorderButton({
    super.key,
    required this.strings,
    required this.onAudioCaptured,
    required this.onError,
  });

  final AppStrings strings;
  final void Function(Uint8List wavBytes, int durationSeconds) onAudioCaptured;
  final void Function(String message) onError;

  @override
  State<VoiceRecorderButton> createState() => _VoiceRecorderButtonState();
}

class _VoiceRecorderButtonState extends State<VoiceRecorderButton> {
  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _streamSub;
  Timer? _timer;
  final BytesBuilder _pcmBuffer = BytesBuilder(copy: false);

  bool _isRecording = false;
  int _elapsedSeconds = 0;
  static const int _maxSeconds = 60;

  @override
  void dispose() {
    _timer?.cancel();
    _streamSub?.cancel();
    _recorder?.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    try {
      final AudioRecorder recorder = AudioRecorder();
      final bool hasPermission = await recorder.hasPermission();
      if (!hasPermission) {
        await recorder.dispose();
        widget.onError(
          widget.strings.isHindi
              ? 'माइक्रोफ़ोन अनुमति नहीं मिली — कृपया ऑडियो फ़ाइल अपलोड करें या टाइप करें।'
              : 'Microphone permission denied — use Audio File upload or type instead.',
        );
        return;
      }

      _pcmBuffer.clear();
      _elapsedSeconds = 0;

      final Stream<Uint8List> stream = await recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );

      _recorder = recorder;
      _streamSub = stream.listen((Uint8List chunk) {
        _pcmBuffer.add(chunk);
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
        if (!mounted) return;
        setState(() {
          _elapsedSeconds++;
        });
        if (_elapsedSeconds >= _maxSeconds) {
          _stopRecording();
        }
      });

      if (mounted) {
        setState(() => _isRecording = true);
      }
    } catch (_) {
      widget.onError(
        widget.strings.isHindi
            ? 'इस ब्राउज़र में माइक्रोफ़ोन उपलब्ध नहीं है — कृपया ऑडियो फ़ाइल अपलोड करें।'
            : 'Microphone unavailable in this browser — try uploading an audio file.',
      );
    }
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    _timer = null;

    try {
      await _recorder?.stop();
    } catch (_) {
      // Ignore stop errors if stream already closed.
    }
    await _streamSub?.cancel();
    _streamSub = null;
    await _recorder?.dispose();
    _recorder = null;

    final Uint8List pcm = _pcmBuffer.takeBytes();
    final int duration = _elapsedSeconds < 1 ? 1 : _elapsedSeconds;

    if (mounted) {
      setState(() => _isRecording = false);
    }

    if (pcm.isNotEmpty) {
      final Uint8List wav = WavEncoder.encodePcm16ToWav(pcm);
      widget.onAudioCaptured(wav, duration);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final String label = _isRecording
        ? '${widget.strings.stopVoice} (${_elapsedSeconds}s)'
        : widget.strings.recordVoice;

    return Semantics(
      button: true,
      label: label,
      child: OutlinedButton.icon(
        onPressed: _toggleRecording,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor:
              _isRecording ? colors.criticalTint : colors.glassFillElevated,
          foregroundColor:
              _isRecording ? colors.critical : colors.textPrimary,
          side: BorderSide(
            color: _isRecording ? colors.critical : colors.glassBorder,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
        icon: Icon(
          _isRecording ? LucideIcons.square : LucideIcons.mic,
          size: 18,
          color: _isRecording ? colors.critical : colors.primaryAccent,
        ),
        label: Text(label),
      ),
    );
  }
}
