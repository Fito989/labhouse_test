import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/network/radio_browser_server_resolver.dart';
import '../../../domain/entities/country.dart';
import '../../../domain/entities/station_filter.dart';
import '../../models/station_dto.dart';

abstract interface class RadioRemoteDataSource {
  Future<List<StationDto>> getTopStations(int limit);
  Future<List<StationDto>> searchStations(StationFilter filter);
  Future<List<String>> getTags(int limit);
  Future<List<Country>> getCountries();
  Future<void> registerClick(String uuid);
}

class RadioRemoteDataSourceImpl implements RadioRemoteDataSource {
  RadioRemoteDataSourceImpl(this._client, this._resolver);

  final http.Client _client;
  final RadioBrowserServerResolver _resolver;

  Future<String> _getBody(String path, [Map<String, String>? query]) async {
    // Try up to twice: a 5xx or transport failure resets the resolved mirror so
    // the retry lands on a different Radio Browser server (individual mirrors go
    // up and down), turning a transient outage into a successful load.
    for (var attempt = 0; attempt < 2; attempt++) {
      final base = await _resolver.resolve();
      final uri = Uri.parse('$base$path').replace(queryParameters: query);
      final http.Response res;
      try {
        res = await _client
            .get(uri, headers: const {'User-Agent': ApiConstants.userAgent})
            .timeout(ApiConstants.requestTimeout);
      } catch (_) {
        _resolver.reset();
        if (attempt == 0) continue;
        throw const NetworkException();
      }
      if (res.statusCode == 200) return res.body;
      if (res.statusCode >= 500) {
        _resolver.reset();
        if (attempt == 0) continue;
      }
      throw ServerException('HTTP ${res.statusCode}');
    }
    throw const ServerException();
  }

  @override
  Future<List<StationDto>> getTopStations(int limit) async {
    final body = await _getBody(ApiConstants.topVote(limit), const {
      'hidebroken': 'true',
    });
    return compute(parseStationList, body);
  }

  @override
  Future<List<StationDto>> searchStations(StationFilter filter) async {
    final reverse = filter.order != StationOrder.name;
    final query = <String, String>{
      'hidebroken': 'true',
      'limit': '${filter.pageSize}',
      'offset': '${filter.offset}',
      'order': _order(filter.order),
      'reverse': '$reverse',
      if (filter.query case final q? when q.trim().isNotEmpty) 'name': q.trim(),
      'tag': ?filter.tag,
      'country': ?filter.country,
      'language': ?filter.language,
    };
    final body = await _getBody(ApiConstants.search, query);
    return compute(parseStationList, body);
  }

  @override
  Future<List<String>> getTags(int limit) async {
    final body = await _getBody(ApiConstants.tags, {
      'order': 'stationcount',
      'reverse': 'true',
      'limit': '$limit',
    });
    return compute(parseNameList, body);
  }

  @override
  Future<List<Country>> getCountries() async {
    final body = await _getBody(ApiConstants.countries, const {
      'order': 'stationcount',
      'reverse': 'true',
    });
    return compute(parseCountryList, body);
  }

  @override
  Future<void> registerClick(String uuid) async {
    try {
      await _getBody(ApiConstants.registerClick(uuid));
    } catch (_) {
      // best-effort; a failed click count must never break playback
    }
  }

  String _order(StationOrder order) => switch (order) {
    StationOrder.votes => 'votes',
    StationOrder.clickCount => 'clickcount',
    StationOrder.name => 'name',
  };
}

/// Top-level for `compute`: extracts the `name` field from a list of objects
/// (used for tags).
List<String> parseNameList(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! List) return const [];
  return decoded
      .whereType<Map<String, dynamic>>()
      .map((e) => e['name'])
      .whereType<String>()
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();
}

/// Top-level for `compute`: extracts `name` + `iso_3166_1` for each country so
/// the UI can show a localized label while filtering by the English name.
List<Country> parseCountryList(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! List) return const [];
  final out = <Country>[];
  for (final e in decoded) {
    if (e is! Map<String, dynamic>) continue;
    final name = (e['name'] as String?)?.trim() ?? '';
    if (name.isEmpty) continue;
    final code = (e['iso_3166_1'] as String?)?.trim().toUpperCase() ?? '';
    out.add(Country(code: code, name: name));
  }
  return out;
}
