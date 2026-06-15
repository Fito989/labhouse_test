import 'package:mockito/annotations.dart';
import 'package:wavelength/data/datasources/remote/radio_remote_data_source.dart';
import 'package:wavelength/domain/repositories/favorites_repository.dart';
import 'package:wavelength/domain/usecases/get_top_stations.dart';

/// Generates nice mocks (no missing-stub exceptions) for the collaborators used
/// across the test suite. Run `dart run build_runner build` to (re)generate
/// `mocks.mocks.dart`.
@GenerateNiceMocks([
  MockSpec<RadioRemoteDataSource>(),
  MockSpec<FavoritesRepository>(),
  MockSpec<GetTopStations>(),
])
void main() {}
