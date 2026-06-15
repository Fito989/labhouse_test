import 'package:flutter_test/flutter_test.dart';
import 'package:wavelength/data/models/station_dto.dart';

void main() {
  group('StationDto.fromJson', () {
    test('parses a valid payload', () {
      final dto = StationDto.fromJson(const {
        'stationuuid': 'abc',
        'name': 'Jazz FM',
        'url_resolved': 'http://s/stream',
        'favicon': 'http://s/i.png',
        'country': 'Spain',
        'codec': 'MP3',
        'bitrate': 128,
        'tags': 'jazz,smooth',
        'votes': 10,
        'lastcheckok': 1,
      });

      expect(dto.uuid, 'abc');
      expect(dto.name, 'Jazz FM');
      expect(dto.tags, ['jazz', 'smooth']);
      expect(dto.bitrate, 128);
      expect(dto.lastCheckOk, isTrue);
    });

    test('throws FormatException when required fields are missing', () {
      expect(
        () => StationDto.fromJson(const {'name': 'x'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('coerces messy types and replaces an empty name', () {
      final dto = StationDto.fromJson(const {
        'stationuuid': 'id',
        'name': '   ',
        'url_resolved': 'u',
        'bitrate': '64',
        'lastcheckok': 0,
        'tags': '',
      });

      expect(dto.name, 'Unknown station');
      expect(dto.bitrate, 64);
      expect(dto.lastCheckOk, isFalse);
      expect(dto.tags, isEmpty);
    });
  });

  test('parseStationList skips malformed entries', () {
    const body =
        '[{"stationuuid":"a","name":"A","url_resolved":"u"},{"bad":true}]';
    final list = parseStationList(body);

    expect(list, hasLength(1));
    expect(list.first.uuid, 'a');
  });

  test('toJson round-trips through fromJson', () {
    const dto = StationDto(uuid: 'a', name: 'A', streamUrl: 'u', tags: ['x']);
    final restored = StationDto.fromJson(dto.toJson());

    expect(restored.uuid, 'a');
    expect(restored.tags, ['x']);
  });
}
