import 'dart:async';

import '../../domain/entities/station.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/local/favorites_local_data_source.dart';
import '../mappers/station_mapper.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(this._local);

  final FavoritesLocalDataSource _local;
  final StreamController<List<Station>> _controller =
      StreamController<List<Station>>.broadcast();

  List<Station> _cache = const [];
  bool _loaded = false;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final dtos = await _local.readAll();
    _cache = dtos.map((d) => d.toEntity()).toList();
    _loaded = true;
  }

  @override
  Stream<List<Station>> watchFavorites() async* {
    await _ensureLoaded();
    yield List.unmodifiable(_cache);
    yield* _controller.stream;
  }

  @override
  List<Station> get current => List.unmodifiable(_cache);

  @override
  bool isFavorite(String uuid) => _cache.any((s) => s.uuid == uuid);

  @override
  Future<void> toggle(Station station) async {
    await _ensureLoaded();
    _cache = isFavorite(station.uuid)
        ? _cache.where((s) => s.uuid != station.uuid).toList()
        : [station, ..._cache];
    _controller.add(List.unmodifiable(_cache));
    await _local.writeAll(_cache.map((s) => s.toDto()).toList());
  }
}
