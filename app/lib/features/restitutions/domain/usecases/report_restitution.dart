import '../../../../core/error/result.dart';
import '../repositories/restitution_repository.dart';

class ReportRestitution {
  const ReportRestitution(this._repository);
  final RestitutionRepository _repository;

  Future<Result<void>> call(
    String recordId, {
    required String reason,
    required String details,
  }) =>
      _repository.reportRestitution(recordId, reason: reason, details: details);
}
