import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Generates and exports printable A4 Situation Report PDFs with Unicode / Devanagari support.
class PdfExportService {
  const PdfExportService._();

  /// Renders and opens the print/download dialog for a SitRep PDF matching [result].
  static Future<void> exportSitRep(TriageResult result) async {
    final Uint8List pdfBytes = await buildPdfBytes(result);
    await Printing.layoutPdf(
      name: 'LIFEBridge_SitRep_${result.id}.pdf',
      onLayout: (PdfPageFormat format) async => pdfBytes,
    );
  }

  /// Builds raw A4 PDF bytes for [result], optionally injecting [themeOverride]
  /// or disabling network font loading during offline unit tests.
  static Future<Uint8List> buildPdfBytes(
    TriageResult result, {
    pw.ThemeData? themeOverride,
    bool loadGoogleFonts = true,
  }) async {
    final pw.ThemeData? theme =
        themeOverride ?? (loadGoogleFonts ? await _resolveFontTheme() : null);

    final pw.Document doc = pw.Document(theme: theme);
    final String timestamp = DateFormat(
      'dd MMM yyyy, HH:mm',
    ).format(result.createdAt);
    final bool hasUnicodeFont = theme != null;

    String safe(String text) {
      if (hasUnicodeFont) return text;
      return text.replaceAll(RegExp(r'[^\x20-\x7E\n\r\t]'), '?');
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) => <pw.Widget>[
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColors.blueGrey50,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: PdfColors.blueGrey200),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Text(
                  'LIFEBridge AI — Situation Report (SitRep)',
                  style: const pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Incident ID: ${result.id}   |   Time: $timestamp   |   Urgency: ${result.urgencyLevel.key}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            safe(result.title),
            style: const pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            safe(
              'Category: ${result.crisisCategory.key}  |  Location: ${result.extractedEntities.locationText}'
              '${result.gpsCoordinates != null ? '  |  GPS: ${result.gpsCoordinates}' : ''}',
            ),
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            safe('People Affected: ${result.extractedEntities.peopleAffected}'),
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 12),
          _sectionHeader('User-Reported Summary'),
          pw.Text(
            safe(result.userReportedSummary),
            style: const pw.TextStyle(fontSize: 11),
          ),
          if (result.visualObservations.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            _sectionHeader('AI Visual Observations (Unverified)'),
            for (final String obs in result.visualObservations)
              pw.Bullet(
                text: safe(obs),
                style: const pw.TextStyle(fontSize: 10.5),
              ),
          ],
          pw.SizedBox(height: 12),
          _sectionHeader('Immediate Actions (Do Now)'),
          for (int i = 0; i < result.doNowSteps.length; i++)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Text(
                safe(
                  '${result.checkedDoIndices.contains(i) ? '[DONE]' : '[ ]'} ${result.doNowSteps[i]}',
                ),
                style: const pw.TextStyle(fontSize: 10.5),
              ),
            ),
          if (result.avoidSteps.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            _sectionHeader('Hazards to Avoid'),
            for (final String avoid in result.avoidSteps)
              pw.Bullet(
                text: safe(avoid),
                style: const pw.TextStyle(fontSize: 10.5),
              ),
          ],
          if (result.verifiedResources.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            _sectionHeader('Verified Official Emergency Helplines (India)'),
            for (final VerifiedResource res in result.verifiedResources)
              pw.Bullet(
                text: safe(
                  '${res.serviceNameEn}: ${res.phoneNumber}'
                  '${res.secondaryNumber != null ? ' / ${res.secondaryNumber}' : ''}',
                ),
                style: const pw.TextStyle(fontSize: 10.5),
              ),
          ],
          pw.SizedBox(height: 16),
          pw.Divider(color: PdfColors.grey300),
          pw.Text(
            'Disclaimer: Generated with AI assistance for rapid crisis coordination. '
            'AI observations are unverified—confirm with emergency authorities and dial 112 in life-threatening emergencies.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static Future<pw.ThemeData?> _resolveFontTheme() async {
    try {
      final pw.Font regular = await PdfGoogleFonts.interRegular();
      final pw.Font bold = await PdfGoogleFonts.interBold();
      final pw.Font devanagari =
          await PdfGoogleFonts.notoSansDevanagariRegular();
      final pw.Font devanagariBold =
          await PdfGoogleFonts.notoSansDevanagariBold();
      return pw.ThemeData.withFont(
        base: regular,
        bold: bold,
        fontFallback: <pw.Font>[devanagari, devanagariBold],
      );
    } catch (_) {
      return null;
    }
  }

  static pw.Widget _sectionHeader(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Text(
        title,
        style: const pw.TextStyle(
          fontSize: 11.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.blueGrey800,
        ),
      ),
    );
  }
}
