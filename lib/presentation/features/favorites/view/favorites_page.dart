import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/station.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_empty.dart';
import '../../../shared/widgets/station_tile.dart';
import '../cubit/favorites_cubit.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.favoritesTab)),
      body: BlocBuilder<FavoritesCubit, List<Station>>(
        builder: (context, favorites) {
          if (favorites.isEmpty) {
            return AppEmpty(
              icon: Icons.favorite_border_rounded,
              title: l10n.noFavoritesTitle,
              message: l10n.noFavoritesMessage,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: favorites.length,
            itemBuilder: (context, i) => StationTile(station: favorites[i]),
          );
        },
      ),
    );
  }
}
