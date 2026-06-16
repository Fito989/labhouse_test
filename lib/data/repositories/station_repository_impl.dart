import '../../core/constants/api_constants.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failure.dart';
import '../../core/error/result.dart';
import '../../domain/entities/country.dart';
import '../../domain/entities/station.dart';
import '../../domain/entities/station_filter.dart';
import '../../domain/repositories/station_repository.dart';
import '../datasources/remote/radio_remote_data_source.dart';
import '../mappers/station_mapper.dart';

class StationRepositoryImpl implements StationRepository {
  StationRepositoryImpl(this._remote);

  final RadioRemoteDataSource _remote;

  @override
  Future<Result<List<Station>>> getTopStations({
    int limit = ApiConstants.defaultPageSize,
  }) {
    return _guard(() async {
      final dtos = await _remote.getTopStations(limit);
      return _sanitize(dtos.map((d) => d.toEntity()));
    });
  }

  @override
  Future<Result<List<Station>>> searchStations(StationFilter filter) {
    return _guard(() async {
      final dtos = await _remote.searchStations(filter);
      return _sanitize(dtos.map((d) => d.toEntity()));
    });
  }

  @override
  Future<Result<List<String>>> getTags({int limit = 50}) =>
      _guard(() => _remote.getTags(limit));

  @override
  Future<Result<List<Country>>> getCountries() =>
      _guard(() => _remote.getCountries());

  @override
  Future<void> registerClick(String uuid) => _remote.registerClick(uuid);

  /// Drops entries without a stream URL and de-duplicates by uuid (the catalog
  /// can return repeats across pages).
  List<Station> _sanitize(Iterable<Station> stations) {
    final seen = <String>{};
    return stations
        .where((s) => s.streamUrl.isNotEmpty && seen.add(s.uuid))
        .toList();
  }

  Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Ok(await body());
    } on NetworkException {
      // ignore: prefer_const_constructors — Err<T> can't be const (generic T)
      return Err(const NetworkFailure());
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (_) {
      // ignore: prefer_const_constructors — Err<T> can't be const (generic T)
      return Err(const ServerFailure());
    }
  }
}
