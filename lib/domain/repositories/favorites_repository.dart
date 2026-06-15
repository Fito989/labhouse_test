import '../entities/station.dart';

/// Persists the user's favorite stations and exposes them reactively so every
/// screen (Discover, Search, Favorites, Now Playing) stays in sync.
abstract interface class FavoritesRepository {
  /// Emits the current list immediately, then on every change.
  Stream<List<Station>> watchFavorites();

  List<Station> get current;

  bool isFavorite(String uuid);

  /// Adds the station if absent, removes it if present.
  Future<void> toggle(Station station);
}
