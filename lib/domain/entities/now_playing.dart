import 'package:equatable/equatable.dart';

import 'station.dart';

/// What is currently on air: the [station] plus any live track metadata
/// (X1 — parsed from the stream's ICY metadata, optionally enriched with
/// album artwork).
class NowPlaying extends Equatable {
  const NowPlaying({
    required this.station,
    this.trackTitle,
    this.artist,
    this.artworkUrl,
  });

  final Station station;
  final String? trackTitle;
  final String? artist;
  final String? artworkUrl;

  bool get hasTrackInfo => trackTitle != null && trackTitle!.isNotEmpty;

  /// "Artist — Title" when both are present; otherwise the title, falling back
  /// to the station name when no metadata is available.
  String get display {
    if (artist != null && artist!.isNotEmpty && hasTrackInfo) {
      return '$artist — $trackTitle';
    }
    return hasTrackInfo ? trackTitle! : station.name;
  }

  NowPlaying copyWith({
    String? trackTitle,
    String? artist,
    String? artworkUrl,
  }) {
    return NowPlaying(
      station: station,
      trackTitle: trackTitle ?? this.trackTitle,
      artist: artist ?? this.artist,
      artworkUrl: artworkUrl ?? this.artworkUrl,
    );
  }

  @override
  List<Object?> get props => [station, trackTitle, artist, artworkUrl];
}
