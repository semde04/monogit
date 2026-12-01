import '../../../../core/error/result.dart';
import '../entities/restitution_report.dart';
import '../repositories/restitution_repository.dart';

class GetRestitutionReports {
  const GetRestitutionReports(this._repository);
  final RestitutionRepository _repository;

  Future<Result<RestitutionReportPage>> call({
    int page = 1,
    int limit = 20,
    String? status,
  }) => _repository.getRestitutionReports(
    page: page,
    limit: limit,
    status: status,
  );
}
