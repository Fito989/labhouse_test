import '../error/result.dart';

/// Contract for a single application operation that returns [R] given
/// [Params]. Use cases stay deliberately thin — one-line delegations to a
/// repository — so the domain layer reads as intent rather than ceremony.
abstract interface class UseCase<R, Params> {
  Future<Result<R>> call(Params params);
}

/// Sentinel for use cases that take no arguments.
class NoParams {
  const NoParams();
}
