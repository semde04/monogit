import '../../../../core/error/result.dart';
import '../entities/restitution.dart';
import '../entities/restitution_report.dart';

abstract interface class RestitutionRepository {
  Future<Result<RestitutionPage>> getRestitutions({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    String? type,
  });
  Future<Result<void>> reportRestitution(
    String recordId, {
    required String reason,
    required String details,
  });
  Future<Result<RestitutionReportPage>> getRestitutionReports({
    int page = 1,
    int limit = 20,
    String? status,
  });
  Future<Result<void>> resolveRestitutionReport(
    String reportId, {
    required String status,
    String? note,
  });
}
