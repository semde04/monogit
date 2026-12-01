import '../../../../core/error/result.dart';
import '../entities/restitution.dart';
import '../repositories/restitution_repository.dart';

class GetRestitutions {
  const GetRestitutions(this._repository);
  final RestitutionRepository _repository;

  Future<Result<RestitutionPage>> call({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    String? type,
  }) => _repository.getRestitutions(
    page: page,
    limit: limit,
    search: search,
    category: category,
    type: type,
  );
}
