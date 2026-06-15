import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/station_artwork.dart';
import '../cubit/player_cubit.dart';
import '../cubit/player_state.dart';

/// Persistent playback bar docked above the bottom navigation. Hidden when
/// nothing is playing; tap opens the full Now Playing screen.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      builder: (context, state) => switch (state) {
        PlayerStopped() => const SizedBox.shrink(),
        final PlayerActive active => _ActiveBar(active: active),
        final PlayerFailure failure => _ErrorBar(failure: failure),
      },
    );
  }
}

class _ActiveBar extends StatelessWidget {
  const _ActiveBar({required this.active});

  final PlayerActive active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final nowPlaying = active.nowPlaying;

    return Material(
      color: scheme.surfaceContainerHigh,
      child: InkWell(
        onTap: () => context.push('/now-playing'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              StationArtwork(
                url: nowPlaying.station.faviconUrl,
                size: 44,
                radius: 10,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      nowPlaying.station.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      nowPlaying.hasTrackInfo
                          ? nowPlaying.display
                          : nowPlaying.station.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (active.isBuffering)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                )
              else
                IconButton(
                  iconSize: 32,
                  icon: Icon(
                    active.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  onPressed: () =>
                      context.read<PlayerCubit>().togglePlayPause(),
                ),
              IconButton(
                tooltip: 'Stop',
                icon: const Icon(Icons.close_rounded),
                onPressed: () => context.read<PlayerCubit>().stop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBar extends StatelessWidget {
  const _ErrorBar({required this.failure});

  final PlayerFailure failure;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Material(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: scheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    failure.station.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: scheme.onErrorContainer,
                    ),
                  ),
                  Text(
                    l10n.playbackError,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.refresh_rounded, color: scheme.onErrorContainer),
              tooltip: l10n.retry,
              onPressed: () =>
                  context.read<PlayerCubit>().play(failure.station),
            ),
            IconButton(
              icon: Icon(Icons.close_rounded, color: scheme.onErrorContainer),
              onPressed: () => context.read<PlayerCubit>().stop(),
            ),
          ],
        ),
      ),
    );
  }
}
