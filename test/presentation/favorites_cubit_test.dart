import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:wavelength/domain/entities/station.dart';
import 'package:wavelength/presentation/features/favorites/cubit/favorites_cubit.dart';

import '../helpers/mocks.mocks.dart';

void main() {
  late MockFavoritesRepository repository;

  setUp(() => repository = MockFavoritesRepository());

  const station = Station(uuid: 'a', name: 'A', streamUrl: 'u');

  blocTest<FavoritesCubit, List<Station>>(
    'emits the list pushed by the repository stream',
    build: () {
      when(
        repository.watchFavorites(),
      ).thenAnswer((_) => Stream.value(const [station]));
      return FavoritesCubit(repository);
    },
    expect: () => const [
      [station],
    ],
  );

  test('toggle delegates to the repository', () async {
    when(
      repository.watchFavorites(),
    ).thenAnswer((_) => const Stream<List<Station>>.empty());
    final cubit = FavoritesCubit(repository);

    await cubit.toggle(station);

    verify(repository.toggle(station)).called(1);
    await cubit.close();
  });
}
