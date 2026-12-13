import 'package:intl/intl.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

/// Formats structured Situation Reports (SitReps) for WhatsApp/SMS & PDF.
class SitRepFormatter {
  const SitRepFormatter._();

  static String formatText(TriageResult result, {String? localeOverride}) {
    final String activeLocale = localeOverride ?? result.languageCode;
    final bool isHindi = activeLocale == 'hi';
    final String timestamp = DateFormat(
      'dd MMM yyyy, HH:mm',
    ).format(result.createdAt);

    final StringBuffer sb = StringBuffer();
    sb.writeln(
      isHindi
          ? '=== LIFEBridge AI स्थिति रिपोर्ट (SitRep) ==='
          : '=== LIFEBridge AI Situation Report (SitRep) ===',
    );
    sb.writeln(
      isHindi
          ? 'घटना आईडी: ${result.id} | समय: $timestamp'
          : 'Incident ID: ${result.id} | Time: $timestamp',
    );
    sb.writeln(
      isHindi
          ? 'तात्कालिकता: ${result.urgencyLevel.key} | श्रेणी: ${result.crisisCategory.key}'
          : 'Urgency: ${result.urgencyLevel.key} | Category: ${result.crisisCategory.key}',
    );
    sb.writeln('${isHindi ? 'शीर्षक' : 'Title'}: ${result.title}');
    sb.writeln(
      '${isHindi ? 'स्थान' : 'Location'}: ${result.extractedEntities.locationText}'
      '${result.gpsCoordinates != null ? ' (GPS: ${result.gpsCoordinates})' : ''}',
    );
    sb.writeln(
      '${isHindi ? 'प्रभावित लोग' : 'People Affected'}: ${result.extractedEntities.peopleAffected}',
    );
    sb.writeln('');
    sb.writeln(
      isHindi
          ? '--- उपयोगकर्ता द्वारा दी गई जानकारी ---'
          : '--- User-Reported Facts ---',
    );
    sb.writeln(result.userReportedSummary);

    if (result.visualObservations.isNotEmpty) {
      sb.writeln('');
      sb.writeln(
        isHindi
            ? '--- AI दृश्य अवलोकन (असत्यापित) ---'
            : '--- AI Visual Observations (Unverified) ---',
      );
      for (final String obs in result.visualObservations) {
        sb.writeln('• $obs');
      }
    }

    sb.writeln('');
    sb.writeln(
      isHindi
          ? '--- तत्काल सुरक्षा जांच सूची ---'
          : '--- Immediate Action Checklist ---',
    );
    for (int i = 0; i < result.doNowSteps.length; i++) {
      final bool done = result.checkedDoIndices.contains(i);
      sb.writeln('${done ? '[x]' : '[ ]'} ${result.doNowSteps[i]}');
    }

    if (result.avoidSteps.isNotEmpty) {
      sb.writeln('');
      sb.writeln(isHindi ? '--- इनसे बचें ---' : '--- Avoid ---');
      for (final String step in result.avoidSteps) {
        sb.writeln('! $step');
      }
    }

    if (result.verifiedResources.isNotEmpty) {
      sb.writeln('');
      sb.writeln(
        isHindi
            ? '--- सत्यापित आपातकालीन हेल्पलाइन ---'
            : '--- Verified Official Helplines ---',
      );
      for (final VerifiedResource res in result.verifiedResources) {
        sb.writeln(
          '• ${res.serviceName(activeLocale)}: ${res.phoneNumber}'
          '${res.secondaryNumber != null ? ' / ${res.secondaryNumber}' : ''}',
        );
      }
    }

    sb.writeln('');
    sb.writeln(
      isHindi
          ? 'अस्वीकरण: AI-सहायता प्राप्त ट्राइएज (असत्यापित)। जीवन-रक्षक आपातकाल में तुरंत 112 पर कॉल करें।'
          : 'Disclaimer: AI-assisted triage (Unverified). Verify with authorities; call 112 immediately in life-threatening emergencies.',
    );

    return sb.toString().trim();
  }
}
