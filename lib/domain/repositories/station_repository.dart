import '../../core/error/result.dart';
import '../entities/country.dart';
import '../entities/station.dart';
import '../entities/station_filter.dart';

/// Single source of truth for the station catalog. Implemented in the data
/// layer; consumed by use cases.
abstract interface class StationRepository {
  Future<Result<List<Station>>> getTopStations({int limit});

  Future<Result<List<Station>>> searchStations(StationFilter filter);

  Future<Result<List<String>>> getTags({int limit});

  Future<Result<List<Country>>> getCountries();

  /// Fire-and-forget: tells Radio Browser a station was played (powers its
  /// click/trending counts). Never throws to the caller.
  Future<void> registerClick(String uuid);
}
