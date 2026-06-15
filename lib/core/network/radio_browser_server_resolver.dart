import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';

/// Resolves which Radio Browser mirror to use for the session.
///
/// The API is served by a pool of mirrors; we fetch the list once, pick one at
/// random (load-spreading), and cache it. If discovery fails we fall back to a
/// known-good host so the app still works.
class RadioBrowserServerResolver {
  RadioBrowserServerResolver(this._client);

  final http.Client _client;
  String? _baseUrl;

  static const String _fallback = 'https://de1.api.radio-browser.info';

  Future<String> resolve() async {
    final cached = _baseUrl;
    if (cached != null) return cached;
    try {
      final res = await _client
          .get(
            Uri.parse(ApiConstants.serverListUrl),
            headers: const {'User-Agent': ApiConstants.userAgent},
          )
          .timeout(ApiConstants.requestTimeout);

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List) {
          final hosts = decoded
              .whereType<Map<String, dynamic>>()
              .map((e) => e['name'])
              .whereType<String>()
              .toList();
          if (hosts.isNotEmpty) {
            return _baseUrl =
                'https://${hosts[Random().nextInt(hosts.length)]}';
          }
        }
      }
    } catch (_) {
      // fall through to the fallback host
    }
    return _baseUrl = _fallback;
  }

  void reset() => _baseUrl = null;
}
