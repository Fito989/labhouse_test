import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../domain/entities/station.dart';
import '../../features/favorites/cubit/favorites_cubit.dart';
import '../../features/player/cubit/player_cubit.dart';
import '../../features/player/cubit/player_state.dart';
import 'audio_visualizer.dart';
import 'station_artwork.dart';
import '../station_subtitle.dart';

/// A station row rendered as a rounded card with a faint shadow that fades and
/// slides in. Rebuilds are scoped with `context.select`.
class StationTile extends StatelessWidget {
  const StationTile({super.key, required this.station});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final subtitle = localizedStationSubtitle(station, lang);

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

    return _FadeSlideIn(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Material(
          color: isCurrent
              ? scheme.primaryContainer.withValues(alpha: 0.5)
              : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          elevation: 1,
          shadowColor: scheme.shadow.withValues(alpha: 0.07),
          surfaceTintColor: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              context.read<PlayerCubit>().play(station, subtitle: subtitle);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  StationArtwork(url: station.faviconUrl, size: 52, radius: 16),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          station.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isCurrent ? scheme.primary : null,
                          ),
                        ),
                        if (subtitle.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isCurrent)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: AudioVisualizer(
                        playing: isPlaying,
                        color: scheme.primary,
                      ),
                    ),
                  IconButton(
                    tooltip: isFavorite
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                    icon: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: isFavorite ? 1 : 0),
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      builder: (context, fill, _) => Icon(
                        Symbols.favorite,
                        fill: fill,
                        color: Color.lerp(
                          scheme.onSurfaceVariant,
                          scheme.primary,
                          fill,
                        ),
                      ),
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      context.read<FavoritesCubit>().toggle(station);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fades and gently slides its child up on first build. The lazy list builder
/// makes tiles animate in as they scroll into view.
class _FadeSlideIn extends StatefulWidget {
  const _FadeSlideIn({required this.child});

  final Widget child;

  @override
  State<_FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<_FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  )..forward();

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.10),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
