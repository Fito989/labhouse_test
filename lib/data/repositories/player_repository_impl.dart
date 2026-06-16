import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../core/error/exceptions.dart';
import '../../core/network/playlist_resolver.dart';
import '../../domain/entities/now_playing.dart';
import '../../domain/entities/playback.dart';
import '../../domain/entities/station.dart';
import '../../domain/repositories/player_repository.dart';

/// Wraps [AudioPlayer] behind the domain [PlayerRepository] contract. Owns the
/// translation between just_audio's streams and our framework-independent
/// [PlaybackSnapshot] / [NowPlaying] models, plus ICY metadata (X1) and
/// playlist resolution (C2).
class PlayerRepositoryImpl implements PlayerRepository {
  PlayerRepositoryImpl(this._player, this._playlistResolver) {
    _wirePlaybackStream();
    _wireIcyStream();
  }

  final AudioPlayer _player;
  final PlaylistResolver _playlistResolver;

  final StreamController<PlaybackSnapshot> _playback =
      StreamController<PlaybackSnapshot>.broadcast();
  final StreamController<NowPlaying?> _nowPlayingCtrl =
      StreamController<NowPlaying?>.broadcast();

  Station? _current;
  NowPlaying? _nowPlaying;
  PlaybackSnapshot _snapshot = PlaybackSnapshot.initial;

  @override
  Stream<PlaybackSnapshot> get playbackStream => _playback.stream;

  @override
  Stream<NowPlaying?> get nowPlayingStream => _nowPlayingCtrl.stream;

  @override
  NowPlaying? get nowPlaying => _nowPlaying;

  void _wirePlaybackStream() {
    _player.playerStateStream.listen((state) {
      _snapshot = _snapshot.copyWith(
        processing: _mapProcessing(state.processingState),
        playing: state.playing,
      );
      _playback.add(_snapshot);
    });
  }

  void _wireIcyStream() {
    _player.icyMetadataStream.listen((icy) {
      final station = _current;
      if (station == null) return;
      final raw = icy?.info?.title?.trim();
      if (raw == null || raw.isEmpty) {
        _emitNowPlaying(NowPlaying(station: station));
        return;
      }
      // Split on the FIRST " - " only; titles are free-form.
      final i = raw.indexOf(' - ');
      final (String? artist, String title) = i == -1
          ? (null, raw)
          : (raw.substring(0, i).trim(), raw.substring(i + 3).trim());
      _emitNowPlaying(
        NowPlaying(station: station, artist: artist, trackTitle: title),
      );
    });
  }

  void _emitNowPlaying(NowPlaying? np) {
    _nowPlaying = np;
    _nowPlayingCtrl.add(np);
  }

  @override
  Future<void> play(Station station, {String? subtitle}) async {
    _current = station;
    _emitNowPlaying(NowPlaying(station: station));
    _snapshot = _snapshot.copyWith(processing: PlaybackProcessing.loading);
    _playback.add(_snapshot);
    final label = subtitle != null && subtitle.isNotEmpty
        ? subtitle
        : station.subtitle;
    try {
      final url = await _playlistResolver.resolve(station.streamUrl);
      await _player.setAudioSource(
        AudioSource.uri(
          Uri.parse(url),
          tag: MediaItem(
            id: station.uuid,
            title: station.name,
            artist: label.isEmpty ? null : label,
            artUri: station.faviconUrl != null
                ? Uri.tryParse(station.faviconUrl!)
                : null,
          ),
        ),
      );
      await _player.play();
    } catch (e, stackTrace) {
      debugPrint(
        'Playback failed for "${station.name}" (${station.streamUrl}): $e',
      );
      debugPrintStack(stackTrace: stackTrace);
      _snapshot = _snapshot.copyWith(
        processing: PlaybackProcessing.idle,
        playing: false,
      );
      _playback.add(_snapshot);
      throw const PlaybackException();
    }
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.play();

  @override
  Future<void> stop() async {
    await _player.stop();
    _current = null;
    _emitNowPlaying(null);
    _snapshot = PlaybackSnapshot.initial;
    _playback.add(_snapshot);
  }

  @override
  Future<void> setVolume(double volume) async {
    final v = volume.clamp(0.0, 1.0);
    await _player.setVolume(v);
    _snapshot = _snapshot.copyWith(volume: v);
    _playback.add(_snapshot);
  }

  @override
  Future<void> dispose() async {
    await _player.dispose();
    await _playback.close();
    await _nowPlayingCtrl.close();
  }

  PlaybackProcessing _mapProcessing(ProcessingState s) => switch (s) {
    ProcessingState.idle => PlaybackProcessing.idle,
    ProcessingState.loading => PlaybackProcessing.loading,
    ProcessingState.buffering => PlaybackProcessing.buffering,
    ProcessingState.ready => PlaybackProcessing.ready,
    ProcessingState.completed => PlaybackProcessing.completed,
  };
}
