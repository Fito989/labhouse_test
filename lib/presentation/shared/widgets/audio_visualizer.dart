import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A stylized equalizer animation that conveys "live" while audio plays.
///
/// It is intentionally synthetic, not a real FFT spectrum: network radio
/// streams don't expose PCM samples, so the bars are driven by a sine function
/// gated on [playing]. When paused, the bars settle to a low resting height.
class AudioVisualizer extends StatefulWidget {
  const AudioVisualizer({
    super.key,
    required this.playing,
    this.barCount = 4,
    this.color,
    this.size = const Size(22, 18),
  });

  final bool playing;
  final int barCount;
  final Color? color;
  final Size size;

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<AudioVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.playing) _controller.repeat();
  }

  @override
  void didUpdateWidget(AudioVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.playing && _controller.isAnimating) {
      _controller.stop();
      _controller.animateTo(0, duration: const Duration(milliseconds: 250));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return SizedBox.fromSize(
      size: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _BarsPainter(
            progress: _controller.value,
            barCount: widget.barCount,
            color: color,
            playing: widget.playing,
          ),
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.progress,
    required this.barCount,
    required this.color,
    required this.playing,
  });

  final double progress;
  final int barCount;
  final Color color;
  final bool playing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final gap = size.width * 0.18 / (barCount - 1).clamp(1, barCount);
    final barWidth = (size.width - gap * (barCount - 1)) / barCount;

    for (var i = 0; i < barCount; i++) {
      final phase = progress * 2 * math.pi + i * 1.2;
      final amplitude = playing ? (0.5 + 0.5 * math.sin(phase)) : 0.2;
      final barHeight = (size.height * (0.25 + 0.75 * amplitude)).clamp(
        3.0,
        size.height,
      );
      final left = i * (barWidth + gap);
      final top = size.height - barHeight;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, barWidth, barHeight),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.progress != progress || old.playing != playing || old.color != color;
}
