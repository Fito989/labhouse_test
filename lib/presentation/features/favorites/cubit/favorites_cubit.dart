import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/station.dart';
import '../../../../domain/repositories/favorites_repository.dart';

/// Exposes the favorites list reactively. The state is simply the current list
/// (empty when there are none); the repository's stream keeps it live across
/// every screen, so heart icons stay in sync.
class FavoritesCubit extends Cubit<List<Station>> {
  FavoritesCubit(this._repository) : super(const []) {
    _subscription = _repository.watchFavorites().listen(emit);
  }

  final FavoritesRepository _repository;
  late final StreamSubscription<List<Station>> _subscription;

  bool isFavorite(String uuid) => state.any((s) => s.uuid == uuid);

  Future<void> toggle(Station station) => _repository.toggle(station);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
