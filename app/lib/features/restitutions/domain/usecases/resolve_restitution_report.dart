import '../../../../core/error/result.dart';
import '../repositories/restitution_repository.dart';

class ResolveRestitutionReport {
  const ResolveRestitutionReport(this._repository);
  final RestitutionRepository _repository;

  Future<Result<void>> call(
    String reportId, {
    required String status,
    String? note,
  }) => _repository.resolveRestitutionReport(
    reportId,
    status: status,
    note: note,
  );
}
