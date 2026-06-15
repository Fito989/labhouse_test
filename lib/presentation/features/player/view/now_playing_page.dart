import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:palette_generator/palette_generator.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/audio_visualizer.dart';
import '../../../shared/widgets/station_artwork.dart';
import '../../favorites/cubit/favorites_cubit.dart';
import '../../settings/cubit/theme_cubit.dart';
import '../cubit/player_cubit.dart';
import '../cubit/player_state.dart';
import '../cubit/sleep_timer_cubit.dart';

/// Full-screen player. Extracts an accent color from the station artwork and
/// pushes it to [ThemeCubit] so the app re-themes to the station (X4); resets
/// on exit.
class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({super.key});

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  ThemeCubit? _themeCubit;
  String? _lastArtUrl;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _themeCubit ??= context.read<ThemeCubit>();
  }

  @override
  void dispose() {
    _themeCubit?.resetSeed();
    super.dispose();
  }

  Future<void> _applyAdaptiveColor(String? url) async {
    if (url == _lastArtUrl) return;
    _lastArtUrl = url;
    final themeCubit = _themeCubit;
    if (themeCubit == null) return;
    if (url == null || url.isEmpty) {
      themeCubit.resetSeed();
      return;
    }
    try {
      final palette = await PaletteGenerator.fromImageProvider(
        CachedNetworkImageProvider(url),
        size: const Size(120, 120),
        maximumColorCount: 8,
      );
      final color =
          palette.vibrantColor?.color ??
          palette.dominantColor?.color ??
          palette.mutedColor?.color;
      if (!mounted) return;
      color != null ? themeCubit.updateSeed(color) : themeCubit.resetSeed();
    } catch (_) {
      if (mounted) themeCubit.resetSeed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<PlayerCubit, PlayerState>(
      listener: (context, state) {
        if (state is PlayerActive) {
          _applyAdaptiveColor(state.station.faviconUrl);
        }
      },
      builder: (context, state) => switch (state) {
        final PlayerActive active => _NowPlayingView(active: active),
        final PlayerFailure failure => _MessageScaffold(
          title: failure.station.name,
          message: l10n.playbackError,
          onRetry: () => context.read<PlayerCubit>().play(failure.station),
        ),
        PlayerStopped() => _MessageScaffold(
          title: l10n.nowPlaying,
          message: '—',
        ),
      },
    );
  }
}

class _NowPlayingView extends StatelessWidget {
  const _NowPlayingView({required this.active});

  final PlayerActive active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final nowPlaying = active.nowPlaying;
    final station = nowPlaying.station;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: Text(l10n.nowPlaying),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primaryContainer.withValues(alpha: 0.7),
              scheme.surface,
              scheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Spacer(),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: scheme.shadow.withValues(alpha: 0.4),
                        blurRadius: 32,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: StationArtwork(
                    url: station.faviconUrl,
                    size: 220,
                    radius: 28,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  station.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  nowPlaying.hasTrackInfo
                      ? nowPlaying.display
                      : station.subtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 20),
                _StatusRow(active: active),
                const Spacer(),
                _VolumeControl(volume: active.snapshot.volume),
                const SizedBox(height: 12),
                _Controls(active: active),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.active});

  final PlayerActive active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final label = active.isBuffering ? l10n.connecting : l10n.live;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 9, color: scheme.primary),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        AudioVisualizer(
          playing: active.isPlaying,
          color: scheme.primary,
          size: const Size(30, 22),
        ),
      ],
    );
  }
}

class _VolumeControl extends StatelessWidget {
  const _VolumeControl({required this.volume});

  final double volume;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PlayerCubit>();
    final muted = volume <= 0;

    return Row(
      children: [
        IconButton(
          icon: Icon(
            muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
          ),
          onPressed: () => cubit.setVolume(muted ? 1 : 0),
        ),
        Expanded(
          child: Slider(
            value: volume.clamp(0.0, 1.0),
            onChanged: cubit.setVolume,
          ),
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.active});

  final PlayerActive active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final station = active.station;
    final isFavorite = context.select<FavoritesCubit, bool>(
      (c) => c.isFavorite(station.uuid),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          iconSize: 28,
          icon: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: isFavorite ? scheme.primary : null,
          ),
          onPressed: () => context.read<FavoritesCubit>().toggle(station),
        ),
        _PlayButton(active: active),
        const _SleepButton(),
      ],
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.active});

  final PlayerActive active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primary),
      child: active.isBuffering
          ? Padding(
              padding: const EdgeInsets.all(22),
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: scheme.onPrimary,
              ),
            )
          : IconButton(
              iconSize: 44,
              color: scheme.onPrimary,
              icon: Icon(
                active.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
              onPressed: () => context.read<PlayerCubit>().togglePlayPause(),
            ),
    );
  }
}

class _SleepButton extends StatelessWidget {
  const _SleepButton();

  static String _format(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  void _open(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sleep = context.read<SleepTimerCubit>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.bedtime_rounded),
              title: Text(l10n.sleepTimer),
            ),
            for (final minutes in const [15, 30, 45, 60])
              ListTile(
                title: Text(l10n.sleepInMinutes(minutes)),
                onTap: () {
                  sleep.start(Duration(minutes: minutes));
                  Navigator.of(sheetContext).pop();
                },
              ),
            ListTile(
              leading: const Icon(Icons.close_rounded),
              title: Text(l10n.sleepTimerOff),
              onTap: () {
                sleep.cancel();
                Navigator.of(sheetContext).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SleepTimerCubit, SleepTimerState>(
      builder: (context, state) {
        if (state.active) {
          return TextButton.icon(
            onPressed: () => _open(context),
            icon: const Icon(Icons.bedtime_rounded),
            label: Text(_format(state.remaining)),
          );
        }
        return IconButton(
          iconSize: 28,
          icon: const Icon(Icons.bedtime_outlined),
          onPressed: () => _open(context),
        );
      },
    );
  }
}

class _MessageScaffold extends StatelessWidget {
  const _MessageScaffold({
    required this.title,
    required this.message,
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
