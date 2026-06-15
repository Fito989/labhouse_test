import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/station_artwork.dart';
import '../cubit/player_cubit.dart';
import '../cubit/player_state.dart';

/// Persistent, floating playback bar shown above the bottom navigation. It
/// slides/fades in when playback starts and out when it stops. Tap opens the
/// full Now Playing screen.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      builder: (context, state) {
        final Widget child = switch (state) {
          PlayerStopped() => const SizedBox(
            key: ValueKey('mp-empty'),
            width: double.infinity,
          ),
          final PlayerActive active => _ActiveBar(
            key: const ValueKey('mp-active'),
            active: active,
          ),
          final PlayerFailure failure => _ErrorBar(
            key: const ValueKey('mp-error'),
            failure: failure,
          ),
        };

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SizeTransition(sizeFactor: animation, child: child),
          ),
          child: child,
        );
      },
    );
  }
}

class _FloatingCard extends StatelessWidget {
  const _FloatingCard({required this.color, required this.child, this.onTap});

  final Color color;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(20),
        elevation: 6,
        shadowColor: scheme.shadow.withValues(alpha: 0.4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _ActiveBar extends StatelessWidget {
  const _ActiveBar({super.key, required this.active});

  final PlayerActive active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final nowPlaying = active.nowPlaying;

    return _FloatingCard(
      color: scheme.surfaceContainerHigh,
      onTap: () => context.push('/now-playing'),
      child: Row(
        children: [
          StationArtwork(
            url: nowPlaying.station.faviconUrl,
            size: 46,
            radius: 12,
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
              onPressed: () => context.read<PlayerCubit>().togglePlayPause(),
            ),
          IconButton(
            tooltip: 'Stop',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => context.read<PlayerCubit>().stop(),
          ),
        ],
      ),
    );
  }
}

class _ErrorBar extends StatelessWidget {
  const _ErrorBar({super.key, required this.failure});

  final PlayerFailure failure;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return _FloatingCard(
      color: scheme.errorContainer,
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
            onPressed: () => context.read<PlayerCubit>().play(failure.station),
          ),
          IconButton(
            icon: Icon(Icons.close_rounded, color: scheme.onErrorContainer),
            onPressed: () => context.read<PlayerCubit>().stop(),
          ),
        ],
      ),
    );
  }
}
