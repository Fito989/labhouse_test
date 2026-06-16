import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/station_subtitle.dart';
import '../../../shared/widgets/station_artwork.dart';
import '../cubit/player_cubit.dart';
import '../cubit/player_state.dart';

/// Persistent, floating playback bar shown above the bottom navigation. Slides
/// and fades in when playback starts and out when it stops. Tap opens the full
/// Now Playing screen.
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
    // Frosted + translucent so it floats like the nav bar over the content.
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 6, 20, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.1),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: child,
                ),
              ),
            ),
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
    final lang = Localizations.localeOf(context).languageCode;

    return _FloatingCard(
      color: scheme.surfaceContainerHigh,
      onTap: () {
        HapticFeedback.selectionClick();
        context.push('/now-playing');
      },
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
                      : localizedStationSubtitle(nowPlaying.station, lang),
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
                active.isPlaying ? Symbols.pause : Symbols.play_arrow,
                fill: 1,
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                context.read<PlayerCubit>().togglePlayPause();
              },
            ),
          IconButton(
            tooltip: 'Stop',
            icon: const Icon(Symbols.close),
            onPressed: () {
              HapticFeedback.lightImpact();
              context.read<PlayerCubit>().stop();
            },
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
    final lang = Localizations.localeOf(context).languageCode;

    return _FloatingCard(
      color: scheme.errorContainer,
      child: Row(
        children: [
          Icon(Symbols.error, color: scheme.onErrorContainer),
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
            icon: Icon(Symbols.refresh, color: scheme.onErrorContainer),
            tooltip: l10n.retry,
            onPressed: () {
              HapticFeedback.lightImpact();
              context.read<PlayerCubit>().play(
                failure.station,
                subtitle: localizedStationSubtitle(failure.station, lang),
              );
            },
          ),
          IconButton(
            icon: Icon(Symbols.close, color: scheme.onErrorContainer),
            onPressed: () {
              HapticFeedback.lightImpact();
              context.read<PlayerCubit>().stop();
            },
          ),
        ],
      ),
    );
  }
}
