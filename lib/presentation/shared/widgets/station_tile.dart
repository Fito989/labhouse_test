import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/station.dart';
import '../../features/favorites/cubit/favorites_cubit.dart';
import '../../features/player/cubit/player_cubit.dart';
import '../../features/player/cubit/player_state.dart';
import 'audio_visualizer.dart';
import 'station_artwork.dart';

/// A single station row: artwork, name/subtitle, a now-playing indicator, and
/// a favorite toggle. Rebuilds are scoped with `context.select` so the whole
/// list doesn't repaint on every playback tick.
class StationTile extends StatelessWidget {
  const StationTile({super.key, required this.station});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final isFavorite = context.select<FavoritesCubit, bool>(
      (c) => c.isFavorite(station.uuid),
    );
    final isCurrent = context.select<PlayerCubit, bool>(
      (c) =>
          c.state is PlayerActive &&
          (c.state as PlayerActive).station.uuid == station.uuid,
    );
    final isPlaying = context.select<PlayerCubit, bool>(
      (c) =>
          c.state is PlayerActive &&
          (c.state as PlayerActive).station.uuid == station.uuid &&
          (c.state as PlayerActive).isPlaying,
    );

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: StationArtwork(url: station.faviconUrl),
      title: Text(
        station.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isCurrent ? scheme.primary : null,
        ),
      ),
      subtitle: station.subtitle.isEmpty
          ? null
          : Text(
              station.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isCurrent)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: AudioVisualizer(playing: isPlaying, color: scheme.primary),
            ),
          IconButton(
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
            ),
            color: isFavorite ? scheme.primary : null,
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            onPressed: () => context.read<FavoritesCubit>().toggle(station),
          ),
        ],
      ),
      onTap: () => context.read<PlayerCubit>().play(station),
    );
  }
}
