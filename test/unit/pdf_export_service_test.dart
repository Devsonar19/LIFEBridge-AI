import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/features/report/services/pdf_export_service.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

void main() {
  group('PdfExportService', () {
    test('builds valid A4 PDF bytes offline for SitRep reports', () async {
      final TriageResult sample = TriageResult(
        id: 'LB-7701',
        createdAt: DateTime(2026, 12, 13, 15, 30),
        crisisCategory: CrisisCategory.flood,
        urgencyLevel: UrgencyLevel.critical,
        urgencyReason: 'Waterlogged school street with live wire risk.',
        title: 'Flood Hazard Near School Gate',
        userReportedSummary: 'Knee-deep water outside gate with stranded kids.',
        visualObservations: const <String>['Tilted electric pole'],
        extractedEntities: const ExtractedEntities(
          locationText: 'Station Road School',
          peopleAffected: '12 students',
          primaryHazards: <String>['Floodwater', 'Electrical risk'],
        ),
        doNowSteps: const <String>[
          'Keep children on upper floor',
          'Dial 112 immediately',
        ],
        avoidSteps: const <String>['Avoid metal railings or poles'],
        missingInfoPrompts: const <String>['Exact ward number?'],
        resourceCategories: const <ResourceCategory>[
          ResourceCategory.nationalEmergency,
          ResourceCategory.disasterManagement,
        ],
        nearbyMapsQueries: const <String>['nearest shelter'],
        confidenceNote: 'Verify electrical isolation with utility team.',
        languageCode: 'en',
        gpsCoordinates: '25.5941, 85.1376',
        checkedDoIndices: const <int>{0},
        verifiedResources: const <VerifiedResource>[
          VerifiedResource(
            id: 'NATIONAL_EMERGENCY',
            serviceNameEn: 'National Emergency Response (ERSS)',
            serviceNameHi: 'राष्ट्रीय आपातकालीन सेवा',
            phoneNumber: '112',
            categoryEn: 'Emergency',
            categoryHi: 'आपातकाल',
            descriptionEn: 'Unified emergency number',
            descriptionHi: 'एकीकृत आपातकालीन नंबर',
            isPrimarySos: true,
          ),
        ],
      );

      final Uint8List pdfBytes = await PdfExportService.buildPdfBytes(
        sample,
        loadGoogleFonts: false,
      );

      expect(pdfBytes.length, greaterThan(500));
      expect(ascii.decode(pdfBytes.sublist(0, 5)), '%PDF-');
    });
  });
}
