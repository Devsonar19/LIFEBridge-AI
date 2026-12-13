import 'package:lifebridge_ai/features/report/services/pdf_export_service.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';

/// Abstraction for exporting a formatted Situation Report (enables testable injection).
abstract class SitRepExporter {
  Future<void> export(TriageResult result);
}

/// Default PDF exporter backed by [PdfExportService].
class PdfSitRepExporter implements SitRepExporter {
  const PdfSitRepExporter();

  @override
  Future<void> export(TriageResult result) =>
      PdfExportService.exportSitRep(result);
}
