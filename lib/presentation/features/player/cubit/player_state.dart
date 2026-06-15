import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../domain/entities/now_playing.dart';
import '../../../../domain/entities/playback.dart';
import '../../../../domain/entities/station.dart';

sealed class PlayerState extends Equatable {
  const PlayerState();

  @override
  List<Object?> get props => [];
}

/// Nothing is playing; the mini-player is hidden.
final class PlayerStopped extends PlayerState {
  const PlayerStopped();
}

/// A station is selected. [snapshot] distinguishes buffering vs playing vs
/// paused, so the UI reads transport state from one place.
final class PlayerActive extends PlayerState {
  const PlayerActive({required this.nowPlaying, required this.snapshot});

  final NowPlaying nowPlaying;
  final PlaybackSnapshot snapshot;

  Station get station => nowPlaying.station;
  bool get isPlaying => snapshot.playing;
  bool get isBuffering => snapshot.isBuffering;

  @override
  List<Object?> get props => [nowPlaying, snapshot];
}

/// The selected station failed to play.
final class PlayerFailure extends PlayerState {
  const PlayerFailure(this.station, this.failure);

  final Station station;
  final Failure failure;

  @override
  List<Object?> get props => [station, failure];
}
