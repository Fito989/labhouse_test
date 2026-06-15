/// Endpoints and tuning constants for the Radio Browser API.
///
/// Paths are relative to a mirror base resolved at runtime (see
/// `RadioBrowserServerResolver`); only the server-list URL is absolute.
class ApiConstants {
  const ApiConstants._();

  /// Round-robin host that returns the list of available mirror servers.
  static const String serverListUrl =
      'https://all.api.radio-browser.info/json/servers';

  /// Radio Browser asks every client to identify itself with a User-Agent.
  static const String userAgent = 'Wavelength/1.0';

  static const int defaultPageSize = 30;
  static const Duration requestTimeout = Duration(seconds: 15);

  static String topVote(int limit) => '/json/stations/topvote/$limit';
  static const String search = '/json/stations/search';
  static const String tags = '/json/tags';
  static const String countries = '/json/countries';
  static String registerClick(String uuid) => '/json/url/$uuid';
}
