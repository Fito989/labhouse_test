import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:wavelength/core/error/failure.dart';
import 'package:wavelength/core/error/result.dart';
import 'package:wavelength/domain/entities/station.dart';
import 'package:wavelength/presentation/features/discover/cubit/stations_cubit.dart';
import 'package:wavelength/presentation/features/discover/cubit/stations_state.dart';

import '../helpers/mocks.mocks.dart';

void main() {
  late MockGetTopStations getTopStations;

  // Mockito needs a dummy for the custom (non-nullable) Result return type.
  setUpAll(() => provideDummy<Result<List<Station>>>(const Ok([])));

  setUp(() => getTopStations = MockGetTopStations());

  const stations = [Station(uuid: 'a', name: 'A', streamUrl: 'u')];

  blocTest<StationsCubit, StationsState>(
    'emits Loaded with stations on success',
    build: () {
      when(
        getTopStations.call(any),
      ).thenAnswer((_) async => const Ok(stations));
      return StationsCubit(getTopStations);
    },
    act: (cubit) => cubit.load(),
    expect: () => const [StationsLoading(), StationsLoaded(stations)],
  );

  blocTest<StationsCubit, StationsState>(
    'emits Error on failure',
    build: () {
      when(
        getTopStations.call(any),
      ).thenAnswer((_) async => const Err(ServerFailure()));
      return StationsCubit(getTopStations);
    },
    act: (cubit) => cubit.load(),
    expect: () => [const StationsLoading(), isA<StationsError>()],
  );
}
