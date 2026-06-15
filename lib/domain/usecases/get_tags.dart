import '../../core/error/result.dart';
import '../../core/usecase/usecase.dart';
import '../repositories/station_repository.dart';

/// Fetches popular genre tags for the search filters.
class GetTags implements UseCase<List<String>, int> {
  const GetTags(this._repository);

  final StationRepository _repository;

  @override
  Future<Result<List<String>>> call([int limit = 50]) =>
      _repository.getTags(limit: limit);
}
