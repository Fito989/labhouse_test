/// Low-level exceptions thrown inside the data layer. Repositories catch these
/// and translate them into [Failure]s before they reach the domain/UI.
library;

class ServerException implements Exception {
  const ServerException([this.message = 'Server error']);

  final String message;

  @override
  String toString() => 'ServerException: $message';
}

class NetworkException implements Exception {
  const NetworkException([this.message = 'Network error']);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

class CacheException implements Exception {
  const CacheException([this.message = 'Cache error']);

  final String message;

  @override
  String toString() => 'CacheException: $message';
}

class PlaybackException implements Exception {
  const PlaybackException([this.message = 'Playback error']);

  final String message;

  @override
  String toString() => 'PlaybackException: $message';
}
