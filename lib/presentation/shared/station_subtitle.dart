import '../../core/i18n/geo_names.dart';
import '../../domain/entities/station.dart';

/// Builds a station's "country · genre · bitrate" line in [lang]. Radio Browser
/// returns the country and genre in English; this localizes them via the
/// shared tables (falling back to the original text) so list tiles, the
/// mini-player and Now Playing all read in the active language.
String localizedStationSubtitle(Station station, String lang) {
  final parts = <String>[];

  final country = station.country;
  if (station.countryCode.isNotEmpty ||
      (country != null && country.isNotEmpty)) {
    final label = localizedCountry(station.countryCode, country ?? '', lang);
    if (label.isNotEmpty) parts.add(label);
  }
  if (station.tags.isNotEmpty) {
    parts.add(localizedGenre(station.tags.first, lang));
  }
  if (station.bitrate > 0) parts.add('${station.bitrate}kbps');

  return parts.join(' · ');
}
