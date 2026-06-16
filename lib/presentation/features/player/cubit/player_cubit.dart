import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../domain/entities/now_playing.dart';
import '../../../../domain/entities/playback.dart';
import '../../../../domain/entities/station.dart';
import '../../../../domain/repositories/player_repository.dart';
import 'player_state.dart';

/// App-scoped: owns playback for the whole session so the mini-player persists
/// across tabs. Re-emits UI state from the repository's playback/now-playing
/// streams.
class PlayerCubit extends Cubit<PlayerState> {
  PlayerCubit(this._repository) : super(const PlayerStopped()) {
    _playbackSub = _repository.playbackStream.listen(_onPlayback);
    _nowPlayingSub = _repository.nowPlayingStream.listen(_onNowPlaying);
  }

  final PlayerRepository _repository;
  late final StreamSubscription<PlaybackSnapshot> _playbackSub;
  late final StreamSubscription<NowPlaying?> _nowPlayingSub;

  NowPlaying? _nowPlaying;
  PlaybackSnapshot _snapshot = PlaybackSnapshot.initial;
  Station? _errorStation;

  Future<void> play(Station station, {String? subtitle}) async {
    _errorStation = null;
    try {
      await _repository.play(station, subtitle: subtitle);
    } catch (_) {
      _errorStation = station;
      emit(PlayerFailure(station, const PlaybackFailure()));
    }
  }

  Future<void> togglePlayPause() async {
    if (state case final PlayerActive active) {
      if (active.isPlaying) {
        await _repository.pause();
      } else {
        await _repository.resume();
      }
    }
  }

  Future<void> stop() => _repository.stop();

  Future<void> setVolume(double volume) => _repository.setVolume(volume);

  void _onPlayback(PlaybackSnapshot snapshot) {
    _snapshot = snapshot;
    if (snapshot.playing) _errorStation = null;
    _sync();
  }

  void _onNowPlaying(NowPlaying? nowPlaying) {
    _nowPlaying = nowPlaying;
    _sync();
  }

  void _sync() {
    if (_errorStation case final station?) {
      emit(PlayerFailure(station, const PlaybackFailure()));
      return;
    }
    final nowPlaying = _nowPlaying;
    emit(
      nowPlaying == null
          ? const PlayerStopped()
          : PlayerActive(nowPlaying: nowPlaying, snapshot: _snapshot),
    );
  }

  @override
  Future<void> close() {
    _playbackSub.cancel();
    _nowPlayingSub.cancel();
    return super.close();
  }
}
