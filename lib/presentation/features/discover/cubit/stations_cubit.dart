import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../../../domain/usecases/get_top_stations.dart';
import 'stations_state.dart';

/// Drives the Discover screen: the most-voted stations from the catalog.
class StationsCubit extends Cubit<StationsState> {
  StationsCubit(this._getTopStations) : super(const StationsLoading());

  final GetTopStations _getTopStations;

  static const int _discoverLimit = 100;

  Future<void> load() async {
    emit(const StationsLoading());
    final result = await _getTopStations(_discoverLimit);
    if (isClosed) return;
    emit(switch (result) {
      Ok(value: final stations) => StationsLoaded(stations),
      Err(failure: final failure) => StationsError(failure),
    });
  }
}
