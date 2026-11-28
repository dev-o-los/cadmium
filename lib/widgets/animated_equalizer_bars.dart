import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated equalizer waveform bars resembling Apple Music's now-playing indicator.
class AnimatedEqualizerBars extends StatefulWidget {
  final Color color;
  final double size;
  final bool isPlaying;

  const AnimatedEqualizerBars({
    super.key,
    this.color = Colors.white,
    this.size = 18,
    this.isPlaying = true,
  });

  @override
  State<AnimatedEqualizerBars> createState() => _AnimatedEqualizerBarsState();
}

class _AnimatedEqualizerBarsState extends State<AnimatedEqualizerBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(AnimatedEqualizerBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _EqualizerBarsPainter(
            animation: _controller,
            color: widget.color,
            isPlaying: widget.isPlaying,
          ),
        ),
      ),
    );
  }
}

class _EqualizerBarsPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;
  final bool isPlaying;

  _EqualizerBarsPainter({
    required this.animation,
    required this.color,
    required this.isPlaying,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = (size.width / 5).clamp(2.0, 3.5);
    final gap = barWidth * 0.7;
    final totalWidth = barWidth * 3 + gap * 2;
    final startX = (size.width - totalWidth) / 2;
    final maxHeight = size.height;
    final t = animation.value * 2 * math.pi;

    final h1 = isPlaying
        ? (0.35 + 0.55 * (0.5 + 0.5 * math.sin(t))).clamp(0.2, 1.0)
        : 0.3;
    final h2 = isPlaying
        ? (0.25 + 0.70 * (0.5 + 0.5 * math.sin(t + 1.8))).clamp(0.2, 1.0)
        : 0.65;
    final h3 = isPlaying
        ? (0.30 + 0.60 * (0.5 + 0.5 * math.sin(t + 3.6))).clamp(0.2, 1.0)
        : 0.4;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final radius = Radius.circular(barWidth / 2);
    final heights = [maxHeight * h1, maxHeight * h2, maxHeight * h3];

    for (var i = 0; i < 3; i++) {
      final x = startX + i * (barWidth + gap);
      final h = heights[i];
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, maxHeight - h, barWidth, h),
        radius,
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EqualizerBarsPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.isPlaying != isPlaying;
  }
}
