import 'dart:convert';

/// Data-layer model mirroring the Radio Browser JSON shape. Never escapes the
/// data layer — repositories map it to the [Station] domain entity.
class StationDto {
  const StationDto({
    required this.uuid,
    required this.name,
    required this.streamUrl,
    this.favicon,
    this.country,
    this.countryCode = '',
    this.codec,
    this.bitrate = 0,
    this.tags = const [],
    this.votes = 0,
    this.lastCheckOk = true,
  });

  final String uuid;
  final String name;
  final String streamUrl;
  final String? favicon;
  final String? country;
  final String countryCode;
  final String? codec;
  final int bitrate;
  final List<String> tags;
  final int votes;
  final bool lastCheckOk;

  /// Validates structure and destructures in one step. Optional fields degrade
  /// gracefully; a [FormatException] is thrown only when the essential
  /// identity/stream fields are missing or mistyped.
  factory StationDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'stationuuid': final String uuid,
        'name': final String name,
        'url_resolved': final String url,
      } =>
        StationDto(
          uuid: uuid,
          name: name.trim().isEmpty ? 'Unknown station' : name.trim(),
          streamUrl: url,
          favicon: _nonEmpty(json['favicon']),
          country: _nonEmpty(json['country']),
          countryCode: _code(json['countrycode']),
          codec: _nonEmpty(json['codec']),
          bitrate: _asInt(json['bitrate']),
          tags: _csv(json['tags']),
          votes: _asInt(json['votes']),
          lastCheckOk: _asBool(json['lastcheckok']),
        ),
      _ => throw const FormatException('Invalid station payload'),
    };
  }

  Map<String, dynamic> toJson() => {
    'stationuuid': uuid,
    'name': name,
    'url_resolved': streamUrl,
    'favicon': favicon,
    'country': country,
    'countrycode': countryCode,
    'codec': codec,
    'bitrate': bitrate,
    'tags': tags.join(','),
    'votes': votes,
    'lastcheckok': lastCheckOk ? 1 : 0,
  };

  static String? _nonEmpty(Object? v) {
    final s = v is String ? v.trim() : null;
    return (s == null || s.isEmpty) ? null : s;
  }

  static String _code(Object? v) => v is String ? v.trim().toUpperCase() : '';

  static int _asInt(Object? v) => switch (v) {
    final int i => i,
    final num n => n.toInt(),
    final String s => int.tryParse(s) ?? 0,
    _ => 0,
  };

  static bool _asBool(Object? v) => switch (v) {
    final bool b => b,
    final num n => n != 0,
    final String s => s == '1' || s.toLowerCase() == 'true',
    _ => true,
  };

  static List<String> _csv(Object? v) {
    if (v is! String || v.trim().isEmpty) return const [];
    return v
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
}

/// Top-level so it can run in a background isolate via `compute`. Malformed
/// individual entries are skipped rather than failing the whole page.
List<StationDto> parseStationList(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! List) return const [];
  return decoded
      .whereType<Map<String, dynamic>>()
      .map((json) {
        try {
          return StationDto.fromJson(json);
        } on FormatException {
          return null;
        }
      })
      .whereType<StationDto>()
      .toList();
}
