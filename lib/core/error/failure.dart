import 'package:equatable/equatable.dart';

/// Base type for all recoverable errors surfaced to the presentation layer.
///
/// Sealed so the UI can pattern-match exhaustively when it needs to react to a
/// specific kind of failure; most screens just render [message].
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// No connectivity / transport-level error.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

/// The remote API responded with a non-success status.
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'The server returned an error.']);
}

/// Reading or writing local storage failed.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read local data.']);
}

/// The audio player could not start or sustain playback.
class PlaybackFailure extends Failure {
  const PlaybackFailure([super.message = "Couldn't play this station."]);
}

/// The request succeeded but returned nothing usable.
class EmptyResultFailure extends Failure {
  const EmptyResultFailure([super.message = 'No results found.']);
}
