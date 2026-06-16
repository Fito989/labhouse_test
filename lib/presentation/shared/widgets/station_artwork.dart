import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Station logo with rounded corners, disk caching, and a graceful fallback
/// for missing/broken images.
class StationArtwork extends StatelessWidget {
  const StationArtwork({super.key, this.url, this.size = 56, this.radius = 14});

  final String? url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget fallback() => Container(
      width: size,
      height: size,
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Symbols.radio,
        size: size * 0.5,
        color: scheme.onSurfaceVariant,
      ),
    );

    final source = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: source == null || source.isEmpty
          ? fallback()
          : CachedNetworkImage(
              imageUrl: source,
              width: size,
              height: size,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 250),
              placeholder: (_, _) => fallback(),
              errorWidget: (_, _, _) => fallback(),
            ),
    );
  }
}
