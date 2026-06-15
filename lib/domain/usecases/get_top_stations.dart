import '../../core/constants/api_constants.dart';
import '../../core/error/result.dart';
import '../../core/usecase/usecase.dart';
import '../entities/station.dart';
import '../repositories/station_repository.dart';

/// Fetches the most-voted stations for the Discover screen.
class GetTopStations implements UseCase<List<Station>, int> {
  const GetTopStations(this._repository);

  final StationRepository _repository;

  @override
  Future<Result<List<Station>>> call([
    int limit = ApiConstants.defaultPageSize,
  ]) => _repository.getTopStations(limit: limit);
}
