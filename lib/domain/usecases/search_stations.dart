import '../../core/error/result.dart';
import '../../core/usecase/usecase.dart';
import '../entities/station.dart';
import '../entities/station_filter.dart';
import '../repositories/station_repository.dart';

/// Searches/filters the catalog (F2). Pagination is encoded in the filter.
class SearchStations implements UseCase<List<Station>, StationFilter> {
  const SearchStations(this._repository);

  final StationRepository _repository;

  @override
  Future<Result<List<Station>>> call(StationFilter filter) =>
      _repository.searchStations(filter);
}
