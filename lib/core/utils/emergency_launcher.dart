import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shared, validated launcher for verified emergency numbers and Google Maps searches.
class EmergencyLauncher {
  const EmergencyLauncher._();

  static final RegExp _validPhonePattern = RegExp(r'^[0-9+*#]{2,15}$');

  /// Launches the OS dialer for a validated [phoneNumber], or copies it cleanly
  /// to the clipboard if dialing is unsupported (e.g. desktop browsers).
  static Future<void> callOrCopy(
    BuildContext context, {
    required String phoneNumber,
    required AppStrings strings,
    Future<bool> Function(Uri uri)? launcher,
  }) async {
    final String cleaned = phoneNumber.replaceAll(RegExp(r'[\s-]'), '');
    if (!_validPhonePattern.hasMatch(cleaned)) return;

    final Uri telUri = Uri(scheme: 'tel', path: cleaned);
    bool launched = false;
    try {
      launched = launcher != null
          ? await launcher(telUri)
          : await launchUrl(telUri);
    } catch (_) {
      launched = false;
    }

    if (!launched && context.mounted) {
      await Clipboard.setData(ClipboardData(text: cleaned));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$cleaned — ${strings.copiedToast}')),
      );
    }
  }

  /// Opens a verified HTTPS Google Maps search for nearby relief facilities.
  static Future<void> openMapsSearch(
    BuildContext context, {
    required String query,
    Future<bool> Function(Uri uri)? launcher,
  }) async {
    final String trimmed = query.trim();
    if (trimmed.isEmpty) return;

    try {
      final Uri uri = Uri.https(
        'www.google.com',
        '/maps/search/',
        <String, String>{'api': '1', 'query': trimmed},
      );
      final bool launched = launcher != null
          ? await launcher(uri)
          : await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        await Clipboard.setData(ClipboardData(text: uri.toString()));
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(uri.toString())));
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(trimmed)));
    }
  }
}
