import 'package:flutter/material.dart';

/// A gently pulsing placeholder list shown while stations load.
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
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color = base.withValues(alpha: 0.35 + 0.4 * _controller.value);
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: widget.itemCount,
          itemBuilder: (context, _) => _SkeletonTile(color: color),
        );
      },
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile({required this.color});

  final Color color;

  Widget _bar(double width, double height) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          const SizedBox(width: 16),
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
    );
  }
}
