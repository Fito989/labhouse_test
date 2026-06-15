import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/exceptions.dart';
import '../../models/station_dto.dart';

/// Persists the favorites list as a single JSON array under one key. Right-sized
/// for a list this small; swappable for a DB behind this interface.
abstract interface class FavoritesLocalDataSource {
  Future<List<StationDto>> readAll();
  Future<void> writeAll(List<StationDto> stations);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  FavoritesLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;
  static const String _key = 'favorites_v1';

  @override
  Future<List<StationDto>> readAll() async {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(StationDto.fromJson)
          .toList();
    } catch (_) {
      throw const CacheException('Corrupt favorites store');
    }
  }

  @override
  Future<void> writeAll(List<StationDto> stations) async {
    final raw = jsonEncode(stations.map((s) => s.toJson()).toList());
    final ok = await _prefs.setString(_key, raw);
    if (!ok) throw const CacheException('Failed to persist favorites');
  }
}
