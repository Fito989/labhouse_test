import 'package:equatable/equatable.dart';

/// Player processing state, decoupled from any specific audio package.
enum PlaybackProcessing { idle, loading, buffering, ready, completed }

/// An immutable snapshot of the player. Note there is deliberately no
/// `position`/`duration`: live radio is continuous, so the UI shows a LIVE
/// indicator rather than a seek bar.
class PlaybackSnapshot extends Equatable {
  const PlaybackSnapshot({
    required this.processing,
    required this.playing,
    required this.volume,
  });

  final PlaybackProcessing processing;
  final bool playing;
  final double volume;

  bool get isBuffering =>
      processing == PlaybackProcessing.loading ||
      processing == PlaybackProcessing.buffering;

  static const PlaybackSnapshot initial = PlaybackSnapshot(
    processing: PlaybackProcessing.idle,
    playing: false,
    volume: 1,
  );

  PlaybackSnapshot copyWith({
    PlaybackProcessing? processing,
    bool? playing,
    double? volume,
  }) {
    return PlaybackSnapshot(
      processing: processing ?? this.processing,
      playing: playing ?? this.playing,
      volume: volume ?? this.volume,
    );
  }

  @override
  List<Object?> get props => [processing, playing, volume];
}
