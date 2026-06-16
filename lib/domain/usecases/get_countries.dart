import '../../core/error/result.dart';
import '../../core/usecase/usecase.dart';
import '../entities/country.dart';
import '../repositories/station_repository.dart';

/// Fetches the list of countries for the search filters.
class GetCountries implements UseCase<List<Country>, NoParams> {
  const GetCountries(this._repository);

  final StationRepository _repository;

  @override
  Future<Result<List<Country>>> call([NoParams params = const NoParams()]) =>
      _repository.getCountries();
}
