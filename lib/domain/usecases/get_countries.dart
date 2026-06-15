import '../../core/error/result.dart';
import '../../core/usecase/usecase.dart';
import '../repositories/station_repository.dart';

/// Fetches the list of countries for the search filters.
class GetCountries implements UseCase<List<String>, NoParams> {
  const GetCountries(this._repository);

  final StationRepository _repository;

  @override
  Future<Result<List<String>>> call([NoParams params = const NoParams()]) =>
      _repository.getCountries();
}
