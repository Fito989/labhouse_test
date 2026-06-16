import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/playlist_resolver.dart';
import '../../core/network/radio_browser_server_resolver.dart';
import '../../data/datasources/local/favorites_local_data_source.dart';
import '../../data/datasources/remote/radio_remote_data_source.dart';
import '../../data/repositories/favorites_repository_impl.dart';
import '../../data/repositories/player_repository_impl.dart';
import '../../data/repositories/station_repository_impl.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../../domain/repositories/player_repository.dart';
import '../../domain/repositories/station_repository.dart';
import '../../domain/usecases/get_countries.dart';
import '../../domain/usecases/get_tags.dart';
import '../../domain/usecases/get_top_stations.dart';
import '../../domain/usecases/search_stations.dart';
import '../../presentation/features/discover/cubit/stations_cubit.dart';
import '../../presentation/features/favorites/cubit/favorites_cubit.dart';
import '../../presentation/features/player/cubit/player_cubit.dart';
import '../../presentation/features/player/cubit/sleep_timer_cubit.dart';
import '../../presentation/features/search/cubit/search_cubit.dart';
import '../../presentation/features/settings/cubit/locale_cubit.dart';
import '../../presentation/features/settings/cubit/theme_cubit.dart';

/// Service locator. Repositories/services are lazy singletons; use cases and
/// route-scoped cubits are factories; session-wide cubits (player, favorites,
/// sleep timer, theme) are singletons so they persist across tabs.
final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  // External
  sl
    ..registerLazySingleton<http.Client>(http.Client.new)
    ..registerLazySingleton<SharedPreferences>(() => prefs)
    ..registerLazySingleton<AudioPlayer>(AudioPlayer.new);

  // Core networking
  sl
    ..registerLazySingleton(() => RadioBrowserServerResolver(sl()))
    ..registerLazySingleton(() => PlaylistResolver(sl()));

  // Data sources
  sl
    ..registerLazySingleton<RadioRemoteDataSource>(
      () => RadioRemoteDataSourceImpl(sl(), sl()),
    )
    ..registerLazySingleton<FavoritesLocalDataSource>(
      () => FavoritesLocalDataSourceImpl(sl()),
    );

  // Repositories
  sl
    ..registerLazySingleton<StationRepository>(
      () => StationRepositoryImpl(sl()),
    )
    ..registerLazySingleton<FavoritesRepository>(
      () => FavoritesRepositoryImpl(sl()),
    )
    ..registerLazySingleton<PlayerRepository>(
      () => PlayerRepositoryImpl(sl(), sl()),
    );

  // Use cases
  sl
    ..registerFactory(() => GetTopStations(sl()))
    ..registerFactory(() => SearchStations(sl()))
    ..registerFactory(() => GetTags(sl()))
    ..registerFactory(() => GetCountries(sl()));

  // Session-scoped cubits
  sl
    ..registerLazySingleton(() => PlayerCubit(sl()))
    ..registerLazySingleton(() => FavoritesCubit(sl()))
    ..registerLazySingleton(() => SleepTimerCubit(sl()))
    ..registerLazySingleton(() => ThemeCubit(sl()))
    ..registerLazySingleton(() => LocaleCubit(sl()));

  // Route-scoped cubits
  sl
    ..registerFactory(() => StationsCubit(sl()))
    ..registerFactory(() => SearchCubit(sl(), sl(), sl()));
}
