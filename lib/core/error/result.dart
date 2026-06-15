import 'failure.dart';

/// A lightweight functional result type: either a success ([Ok]) carrying a
/// value, or a failure ([Err]) carrying a [Failure].
///
/// Sealed so callers can `switch` over both cases exhaustively, e.g.:
///
/// ```dart
/// emit(switch (result) {
///   Ok(value: final stations) => Loaded(stations),
///   Err(failure: final f)     => Error(f),
/// });
/// ```
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
