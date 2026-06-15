import 'package:flutter_test/flutter_test.dart';
import 'package:wavelength/domain/entities/now_playing.dart';
import 'package:wavelength/domain/entities/station.dart';

void main() {
  const station = Station(uuid: 'a', name: 'Radio One', streamUrl: 'u');

  group('NowPlaying.display', () {
    test('shows "artist — title" when both are present', () {
      const np = NowPlaying(
        station: station,
        artist: 'Daft Punk',
        trackTitle: 'Get Lucky',
      );
      expect(np.display, 'Daft Punk — Get Lucky');
      expect(np.hasTrackInfo, isTrue);
    });

    test('shows the title alone when there is no artist', () {
      const np = NowPlaying(station: station, trackTitle: 'News');
      expect(np.display, 'News');
    });

    test('falls back to the station name with no track info', () {
      const np = NowPlaying(station: station);
      expect(np.display, 'Radio One');
      expect(np.hasTrackInfo, isFalse);
    });
  });
}
