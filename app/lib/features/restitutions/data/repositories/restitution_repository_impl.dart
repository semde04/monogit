import '../../../../core/error/result.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/entities/restitution.dart';
import '../../domain/entities/restitution_report.dart';
import '../../domain/repositories/restitution_repository.dart';
import '../datasources/restitution_remote_data_source.dart';

class RestitutionRepositoryImpl implements RestitutionRepository {
  const RestitutionRepositoryImpl(this._remote);
  final RestitutionRemoteDataSource _remote;

  @override
  Future<Result<RestitutionPage>> getRestitutions({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    String? type,
  }) => captureApi(
    () => _remote.getRestitutions(
      page: page,
      limit: limit,
      search: search,
      category: category,
      type: type,
    ),
  );

  @override
  Future<Result<void>> reportRestitution(
    String recordId, {
    required String reason,
    required String details,
  }) => captureApi(
    () => _remote.reportRestitution(recordId, reason: reason, details: details),
  );

  @override
  Future<Result<RestitutionReportPage>> getRestitutionReports({
    int page = 1,
    int limit = 20,
    String? status,
  }) => captureApi(
    () =>
        _remote.getRestitutionReports(page: page, limit: limit, status: status),
  );

  @override
  Future<Result<void>> resolveRestitutionReport(
    String reportId, {
    required String status,
    String? note,
  }) => captureApi(
    () =>
        _remote.resolveRestitutionReport(reportId, status: status, note: note),
  );
}
