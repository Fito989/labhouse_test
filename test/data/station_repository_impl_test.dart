import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:wavelength/core/error/exceptions.dart';
import 'package:wavelength/core/error/failure.dart';
import 'package:wavelength/core/error/result.dart';
import 'package:wavelength/data/models/station_dto.dart';
import 'package:wavelength/data/repositories/station_repository_impl.dart';
import 'package:wavelength/domain/entities/station.dart';

import '../helpers/mocks.mocks.dart';

void main() {
  late MockRadioRemoteDataSource remote;
  late StationRepositoryImpl repository;

  setUp(() {
    remote = MockRadioRemoteDataSource();
    repository = StationRepositoryImpl(remote);
  });

  test(
    'getTopStations maps DTOs to entities and de-duplicates by uuid',
    () async {
      when(remote.getTopStations(any)).thenAnswer(
        (_) async => const [
          StationDto(uuid: 'a', name: 'A', streamUrl: 'u1'),
          StationDto(uuid: 'a', name: 'A duplicate', streamUrl: 'u1'),
          StationDto(uuid: 'b', name: 'B', streamUrl: 'u2'),
        ],
      );

      final result = await repository.getTopStations(limit: 10);

      expect(result, isA<Ok<List<Station>>>());
      final stations = (result as Ok<List<Station>>).value;
      expect(stations.map((s) => s.uuid), ['a', 'b']);
    },
  );

  test('drops entries without a stream URL', () async {
    when(remote.getTopStations(any)).thenAnswer(
      (_) async => const [
        StationDto(uuid: 'a', name: 'A', streamUrl: ''),
        StationDto(uuid: 'b', name: 'B', streamUrl: 'u'),
      ],
    );

    final result = await repository.getTopStations();
    final stations = (result as Ok<List<Station>>).value;

    expect(stations.map((s) => s.uuid), ['b']);
  });

  test('translates NetworkException into NetworkFailure', () async {
    when(remote.getTopStations(any)).thenThrow(const NetworkException());

    final result = await repository.getTopStations();

    expect(result, isA<Err<List<Station>>>());
    expect((result as Err<List<Station>>).failure, isA<NetworkFailure>());
  });

  test('translates ServerException into ServerFailure', () async {
    when(remote.getTopStations(any)).thenThrow(const ServerException('500'));

    final result = await repository.getTopStations();

    expect((result as Err<List<Station>>).failure, isA<ServerFailure>());
  });
}
