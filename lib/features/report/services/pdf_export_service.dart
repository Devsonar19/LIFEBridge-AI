import 'package:intl/intl.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Generates and exports printable A4 Situation Report PDFs.
class PdfExportService {
  const PdfExportService._();

  static Future<void> exportSitRep(TriageResult result) async {
    final pw.Document doc = pw.Document();
    final String timestamp =
        DateFormat('dd MMM yyyy, HH:mm').format(result.createdAt);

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
            result.title,
            style: const pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'Category: ${result.crisisCategory.key}  |  Location: ${result.extractedEntities.locationText}'
            '${result.gpsCoordinates != null ? '  |  GPS: ${result.gpsCoordinates}' : ''}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            'People Affected: ${result.extractedEntities.peopleAffected}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 12),
          _sectionHeader('User-Reported Summary'),
          pw.Text(result.userReportedSummary, style: const pw.TextStyle(fontSize: 11)),
          if (result.visualObservations.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            _sectionHeader('AI Visual Observations (Unverified)'),
            for (final String obs in result.visualObservations)
              pw.Bullet(text: obs, style: const pw.TextStyle(fontSize: 10.5)),
          ],
          pw.SizedBox(height: 12),
          _sectionHeader('Immediate Actions (Do Immediately)'),
          for (int i = 0; i < result.doNowSteps.length; i++)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Text(
                '${result.checkedDoIndices.contains(i) ? '[DONE]' : '[ ]'} ${result.doNowSteps[i]}',
                style: const pw.TextStyle(fontSize: 10.5),
              ),
            ),
          if (result.avoidSteps.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            _sectionHeader('Hazards to Avoid'),
            for (final String avoid in result.avoidSteps)
              pw.Bullet(text: avoid, style: const pw.TextStyle(fontSize: 10.5)),
          ],
          if (result.verifiedResources.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            _sectionHeader('Verified Official Emergency Helplines (India)'),
            for (final VerifiedResource res in result.verifiedResources)
              pw.Bullet(
                text: '${res.serviceNameEn}: ${res.phoneNumber}'
                    '${res.secondaryNumber != null ? ' / ${res.secondaryNumber}' : ''}',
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

    await Printing.layoutPdf(
      name: 'LIFEBridge_SitRep_${result.id}.pdf',
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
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
