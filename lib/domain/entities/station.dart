import 'package:equatable/equatable.dart';

import '../../core/extensions/string_casing.dart';

/// A radio station the user can play. This is the clean domain model — the API
/// shape (`StationDto`) never leaks past the data layer.
///
/// Identity is the [uuid] alone, so stations de-duplicate correctly across
/// paginated pages and favorite toggles compare by station, not by every field.
class Station extends Equatable {
  const Station({
    required this.uuid,
    required this.name,
    required this.streamUrl,
    this.faviconUrl,
    this.country,
    this.countryCode = '',
    this.codec,
    this.bitrate = 0,
    this.tags = const [],
    this.votes = 0,
    this.isHealthy = true,
  });

  final String uuid;
  final String name;

  /// The resolved stream URL. May point at a `.pls`/`.m3u` playlist — the
  /// player layer resolves those to a playable URL before use.
  final String streamUrl;

  final String? faviconUrl;

  /// English country name from the API (used for the background notification).
  final String? country;

  /// ISO 3166-1 alpha-2 code; lets the UI show a localized country name.
  final String countryCode;

  final String? codec;
  final int bitrate;
  final List<String> tags;
  final int votes;

  /// Mirrors Radio Browser's `lastcheckok`; healthy stations are preferred.
  final bool isHealthy;

  String get subtitle {
    final parts = <String>[
      if (country != null && country!.isNotEmpty) country!,
      if (tags.isNotEmpty) tags.first.titleCase,
      if (bitrate > 0) '${bitrate}kbps',
    ];
    return parts.join(' · ');
  }

  @override
  List<Object?> get props => [uuid];
}
