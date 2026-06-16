import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/station_subtitle.dart';
import '../../../shared/widgets/audio_visualizer.dart';
import '../../../shared/widgets/station_artwork.dart';
import '../../favorites/cubit/favorites_cubit.dart';
import '../cubit/player_cubit.dart';
import '../cubit/player_state.dart';
import '../cubit/sleep_timer_cubit.dart';

/// Full-screen player. Uses the app's selected theme colors throughout (no
/// per-station re-tinting).
class NowPlayingPage extends StatelessWidget {
  const NowPlayingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    return _DragToDismiss(
      child: BlocBuilder<PlayerCubit, PlayerState>(
        builder: (context, state) => switch (state) {
          final PlayerActive active => _NowPlayingView(active: active),
          final PlayerFailure failure => _MessageScaffold(
            title: failure.station.name,
            message: l10n.playbackError,
            onRetry: () => context.read<PlayerCubit>().play(
              failure.station,
              subtitle: localizedStationSubtitle(failure.station, lang),
            ),
          ),
          PlayerStopped() => _MessageScaffold(
            title: l10n.nowPlaying,
            message: '—',
          ),
        },
      ),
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
    final lang = Localizations.localeOf(context).languageCode;
    final nowPlaying = active.nowPlaying;
    final station = nowPlaying.station;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Symbols.keyboard_arrow_down),
          onPressed: () {
            HapticFeedback.selectionClick();
            context.pop();
          },
        ),
        centerTitle: true,
        title: Text(l10n.nowPlaying),
      ),
      body: DecoratedBox(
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
                        color: scheme.shadow.withValues(alpha: 0.12),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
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
                      : localizedStationSubtitle(station, lang),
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
              Icon(Symbols.circle, fill: 1, size: 9, color: scheme.primary),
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
          icon: Icon(muted ? Symbols.volume_off : Symbols.volume_up, fill: 1),
          onPressed: () {
            HapticFeedback.selectionClick();
            cubit.setVolume(muted ? 1 : 0);
          },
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
          icon: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: isFavorite ? 1 : 0),
            duration: const Duration(milliseconds: 250),
            builder: (context, fill, _) => Icon(
              Symbols.favorite,
              fill: fill,
              color: Color.lerp(scheme.onSurfaceVariant, scheme.primary, fill),
            ),
          ),
          onPressed: () {
            HapticFeedback.selectionClick();
            context.read<FavoritesCubit>().toggle(station);
          },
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
                active.isPlaying ? Symbols.pause : Symbols.play_arrow,
                fill: 1,
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                context.read<PlayerCubit>().togglePlayPause();
              },
            ),
    );
  }
}

class _SleepButton extends StatelessWidget {
  const _SleepButton();

  static String _format(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  void _open(BuildContext context) {
    HapticFeedback.selectionClick();
    final l10n = AppLocalizations.of(context);
    final sleep = context.read<SleepTimerCubit>();
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Symbols.bedtime),
              title: Text(l10n.sleepTimer),
            ),
            for (final minutes in const [15, 30, 45, 60])
              ListTile(
                title: Text(l10n.sleepInMinutes(minutes)),
                onTap: () {
                  HapticFeedback.lightImpact();
                  sleep.start(Duration(minutes: minutes));
                  Navigator.of(sheetContext).pop();
                },
              ),
            ListTile(
              leading: const Icon(Symbols.close),
              title: Text(l10n.sleepTimerOff),
              onTap: () {
                HapticFeedback.selectionClick();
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
            icon: const Icon(Symbols.bedtime, fill: 1),
            label: Text(_format(state.remaining)),
          );
        }
        return IconButton(
          iconSize: 28,
          icon: const Icon(Symbols.bedtime),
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
          icon: const Icon(Symbols.keyboard_arrow_down),
          onPressed: () {
            HapticFeedback.selectionClick();
            context.pop();
          },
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
                icon: const Icon(Symbols.refresh),
                label: Text(l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lets Now Playing be flicked downward to dismiss, so it reads as a sheet
/// presented over the tabs rather than another page. The content follows the
/// finger; on release it either pops (the route's slide-down reverse transition
/// finishes the motion) or springs back to rest.
class _DragToDismiss extends StatefulWidget {
  const _DragToDismiss({required this.child});

  final Widget child;

  @override
  State<_DragToDismiss> createState() => _DragToDismissState();
}

class _DragToDismissState extends State<_DragToDismiss>
    with SingleTickerProviderStateMixin {
  static const double _dismissDistance = 130;
  static const double _dismissVelocity = 800;

  late final AnimationController _controller =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 240),
      )..addListener(() {
        final spring = _spring;
        if (spring != null) setState(() => _dy = spring.value);
      });

  Animation<double>? _spring;
  double _dy = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onUpdate(DragUpdateDetails details) {
    _controller.stop();
    setState(() => _dy = (_dy + details.delta.dy).clamp(0.0, 600.0));
  }

  void _onEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dy;
    if (_dy > _dismissDistance || velocity > _dismissVelocity) {
      HapticFeedback.lightImpact();
      context.pop();
      return;
    }
    _spring = Tween<double>(
      begin: _dy,
      end: 0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onUpdate,
      onVerticalDragEnd: _onEnd,
      child: Transform.translate(offset: Offset(0, _dy), child: widget.child),
    );
  }
}
