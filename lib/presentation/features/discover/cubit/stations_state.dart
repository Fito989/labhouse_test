import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../domain/entities/station.dart';

sealed class StationsState extends Equatable {
  const StationsState();

  @override
  List<Object?> get props => [];
}

final class StationsLoading extends StationsState {
  const StationsLoading();
}

final class StationsLoaded extends StationsState {
  const StationsLoaded(this.stations);

  final List<Station> stations;

  @override
  List<Object?> get props => [stations];
}

final class StationsError extends StationsState {
  const StationsError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
