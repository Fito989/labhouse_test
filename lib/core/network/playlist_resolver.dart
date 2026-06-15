import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';

/// Radio Browser's `url_resolved` is sometimes a `.pls`/`.m3u` *playlist* file
/// rather than a raw audio stream — which the player can't open directly. This
/// fetches the playlist and extracts the first usable stream URL.
///
/// `.m3u8` (HLS) is intentionally left untouched: the player handles it
/// natively. On any failure we return the original URL and let the player
/// surface the error.
class PlaylistResolver {
  PlaylistResolver(this._client);

  final http.Client _client;

  static final RegExp _playlistExt = RegExp(
    r'\.(pls|m3u)(\?|$)',
    caseSensitive: false,
  );

  Future<String> resolve(String url) async {
    if (!_playlistExt.hasMatch(url)) return url; // direct stream or HLS
    try {
      final res = await _client
          .get(
            Uri.parse(url),
            headers: const {'User-Agent': ApiConstants.userAgent},
          )
          .timeout(ApiConstants.requestTimeout);
      if (res.statusCode != 200) return url;

      for (final rawLine in const LineSplitter().convert(res.body)) {
        final line = rawLine.trim();
        if (line.toLowerCase().startsWith('file1=')) {
          return line.substring(6).trim(); // .pls entry
        }
        if (line.isNotEmpty && !line.startsWith('#')) {
          return line; // .m3u: first non-comment line
        }
      }
    } catch (_) {
      // fall back to the original URL
    }
    return url;
  }
}
