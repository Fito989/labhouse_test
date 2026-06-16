import 'package:flutter/material.dart';

/// A gently pulsing placeholder list shown while stations load. Each item is a
/// rounded, shadowed card matching [StationTile] so the layout doesn't jump
/// when real data arrives.
class StationListSkeleton extends StatefulWidget {
  const StationListSkeleton({super.key, this.itemCount = 9});

  final int itemCount;

  @override
  State<StationListSkeleton> createState() => _StationListSkeletonState();
}

class _StationListSkeletonState extends State<StationListSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final shimmer = Color.lerp(
          scheme.surfaceContainerHighest,
          scheme.outlineVariant,
          _controller.value,
        )!;
        return ListView.builder(
          padding: const EdgeInsets.only(top: 4, bottom: 16),
          itemCount: widget.itemCount,
          itemBuilder: (context, _) =>
              _SkeletonCard(shimmer: shimmer, scheme: scheme),
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.shimmer, required this.scheme});

  final Color shimmer;
  final ColorScheme scheme;

  Widget _bar(double width, double height) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: shimmer,
      borderRadius: BorderRadius.circular(6),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        elevation: 1,
        shadowColor: scheme.shadow.withValues(alpha: 0.07),
        surfaceTintColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: shimmer,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _bar(160, 14),
                  const SizedBox(height: 8),
                  _bar(100, 12),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
