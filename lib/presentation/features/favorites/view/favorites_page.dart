import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../domain/entities/station.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_empty.dart';
import '../../../shared/widgets/floating_nav_bar.dart';
import '../../../shared/widgets/station_tile.dart';
import '../../player/cubit/player_cubit.dart';
import '../../player/cubit/player_state.dart';
import '../cubit/favorites_cubit.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final playing = context.select<PlayerCubit, bool>(
      (c) => c.state is! PlayerStopped,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.favoritesTab)),
      body: BlocBuilder<FavoritesCubit, List<Station>>(
        builder: (context, favorites) {
          final Widget child = favorites.isEmpty
              ? AppEmpty(
                  key: const ValueKey('empty'),
                  icon: Symbols.favorite,
                  title: l10n.noFavoritesTitle,
                  message: l10n.noFavoritesMessage,
                )
              : ListView.builder(
                  key: const ValueKey('list'),
                  padding: EdgeInsets.only(
                    top: 16,
                    bottom: homeBottomInset(context, playing: playing),
                  ),
                  itemCount: favorites.length,
                  itemBuilder: (context, i) =>
                      StationTile(station: favorites[i]),
                );

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: child,
          );
        },
      ),
    );
  }
}
