import '../entities/now_playing.dart';
import '../entities/playback.dart';
import '../entities/station.dart';

/// Facade over the audio engine. Keeps the rest of the app independent of the
/// concrete player package (just_audio) and trivially mockable in tests.
abstract interface class PlayerRepository {
  Stream<PlaybackSnapshot> get playbackStream;

  /// Live "now playing" info, including ICY track metadata (X1). Null when
  /// nothing is playing.
  Stream<NowPlaying?> get nowPlayingStream;

  NowPlaying? get nowPlaying;

  /// [subtitle] is the localized "country · genre · bitrate" line shown in the
  /// system/lock-screen notification; falls back to the station's own English
  /// subtitle when omitted.
  Future<void> play(Station station, {String? subtitle});
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();

  /// Player gain in the range 0.0–1.0 (distinct from OS hardware volume).
  Future<void> setVolume(double volume);

  Future<void> dispose();
}
