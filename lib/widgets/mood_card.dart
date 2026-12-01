import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'apple_pressable.dart';
import 'wavify_logo.dart';

/// Definition for a Mood card in "Find Your Mood" and its "Show all" grid,
/// matching the exact flat background, pale stroke color, and emblem geometry.
class MoodDefinition {
  final String title;
  final Color color;
  final Color strokeColor;
  final String iconType;
  final List<String> innerTubeKeys;

  const MoodDefinition({
    required this.title,
    required this.color,
    required this.strokeColor,
    required this.iconType,
    this.innerTubeKeys = const [],
  });
}

/// All 28 moods matching the Find Your Mood catalog, exact colors, and order.
const List<MoodDefinition> kAllMoodDefinitions = [
  MoodDefinition(
    title: 'Energy',
    color: Color(0xFF1EBD38),
    strokeColor: Color(0xFFE2F6A2),
    iconType: 'energy',
    innerTubeKeys: ['Energize', 'Energy'],
  ),
  MoodDefinition(
    title: 'Relax',
    color: Color(0xFF31AFF3),
    strokeColor: Color(0xFFB4E9FF),
    iconType: 'relax',
    innerTubeKeys: ['Chill', 'Relax'],
  ),
  MoodDefinition(
    title: 'Feeling Blue',
    color: Color(0xFF253AB2),
    strokeColor: Color(0xFF6CC4FF),
    iconType: 'feelingBlue',
    innerTubeKeys: ['Sad', 'Feeling Blue'],
  ),
  MoodDefinition(
    title: 'Feel Good',
    color: Color(0xFFF2A900),
    strokeColor: Color(0xFFFFE8A0),
    iconType: 'feelGood',
    innerTubeKeys: ['Feel good', 'Feel Good'],
  ),
  MoodDefinition(
    title: 'Focus',
    color: Color(0xFFF28400),
    strokeColor: Color(0xFFFFD6A4),
    iconType: 'focus',
    innerTubeKeys: ['Focus'],
  ),
  MoodDefinition(
    title: 'Heartbreak',
    color: Color(0xFFEA3520),
    strokeColor: Color(0xFFFFA690),
    iconType: 'heartbreak',
    innerTubeKeys: ['Sad', 'Heartbreak'],
  ),
  MoodDefinition(
    title: 'Love',
    color: Color(0xFFF34CA0),
    strokeColor: Color(0xFFFFB8DC),
    iconType: 'love',
    innerTubeKeys: ['Romance', 'Love'],
  ),
  MoodDefinition(
    title: 'After Hours',
    color: Color(0xFF3A1F78),
    strokeColor: Color(0xFFC9B6FF),
    iconType: 'afterHours',
    innerTubeKeys: ['After Hours', 'Chill'],
  ),
  MoodDefinition(
    title: 'Alone Time',
    color: Color(0xFF2C6E8C),
    strokeColor: Color(0xFFA9E2F5),
    iconType: 'aloneTime',
    innerTubeKeys: ['Alone Time', 'Chill'],
  ),
  MoodDefinition(
    title: 'Chill',
    color: Color(0xFF138A86),
    strokeColor: Color(0xFFA6F0E6),
    iconType: 'chill',
    innerTubeKeys: ['Chill'],
  ),
  MoodDefinition(
    title: 'Commuting',
    color: Color(0xFF17855F),
    strokeColor: Color(0xFFA8EFD0),
    iconType: 'commuting',
    innerTubeKeys: ['Commute', 'Commuting'],
  ),
  MoodDefinition(
    title: 'Eating & Cooking',
    color: Color(0xFFD9621A),
    strokeColor: Color(0xFFFFD3A8),
    iconType: 'eatingCooking',
    innerTubeKeys: ['Eating & Cooking'],
  ),
  MoodDefinition(
    title: 'Evening',
    color: Color(0xFF2A3A8C),
    strokeColor: Color(0xFFB8C6FF),
    iconType: 'evening',
    innerTubeKeys: ['Evening', 'Chill'],
  ),
  MoodDefinition(
    title: 'Fitness',
    color: Color(0xFF8DB014),
    strokeColor: Color(0xFFEFFFA8),
    iconType: 'fitness',
    innerTubeKeys: ['Workout', 'Fitness'],
  ),
  MoodDefinition(
    title: 'Gaming',
    color: Color(0xFF239A2A),
    strokeColor: Color(0xFFB8FFB0),
    iconType: 'gaming',
    innerTubeKeys: ['Gaming'],
  ),
  MoodDefinition(
    title: 'Home',
    color: Color(0xFF0E8A6C),
    strokeColor: Color(0xFFA8F2DB),
    iconType: 'home',
    innerTubeKeys: ['Home', 'Chill'],
  ),
  MoodDefinition(
    title: 'Morning',
    color: Color(0xFFF08C1A),
    strokeColor: Color(0xFFFFE2A6),
    iconType: 'morning',
    innerTubeKeys: ['Morning', 'Feel good'],
  ),
  MoodDefinition(
    title: 'Motivation',
    color: Color(0xFFC01E4A),
    strokeColor: Color(0xFFFFB3C6),
    iconType: 'motivation',
    innerTubeKeys: ['Motivation', 'Energize'],
  ),
  MoodDefinition(
    title: 'Outdoors',
    color: Color(0xFF4C8A1E),
    strokeColor: Color(0xFFD4F5A8),
    iconType: 'outdoors',
    innerTubeKeys: ['Outdoors'],
  ),
  MoodDefinition(
    title: 'Party',
    color: Color(0xFFC2287A),
    strokeColor: Color(0xFFFFC0E0),
    iconType: 'party',
    innerTubeKeys: ['Party'],
  ),
  MoodDefinition(
    title: 'Sleep',
    color: Color(0xFF26266E),
    strokeColor: Color(0xFFC2C6FF),
    iconType: 'sleep',
    innerTubeKeys: ['Sleep'],
  ),
  MoodDefinition(
    title: 'Social',
    color: Color(0xFFE0507A),
    strokeColor: Color(0xFFFFD0DE),
    iconType: 'social',
    innerTubeKeys: ['Social', 'Party'],
  ),
  MoodDefinition(
    title: 'Sports',
    color: Color(0xFF1C6CD0),
    strokeColor: Color(0xFFB8D8FF),
    iconType: 'sports',
    innerTubeKeys: ['Sports', 'Workout'],
  ),
  MoodDefinition(
    title: 'Summertime Sounds',
    color: Color(0xFFFF8C00),
    strokeColor: Color(0xFFFFE6A8),
    iconType: 'summertime',
    innerTubeKeys: ['Summertime Sounds', 'Feel good'],
  ),
  MoodDefinition(
    title: 'Holiday',
    color: Color(0xFFC62828),
    strokeColor: Color(0xFFFFC8C8),
    iconType: 'holiday',
    innerTubeKeys: ['Holiday'],
  ),
  MoodDefinition(
    title: 'Weekend',
    color: Color(0xFF7A3CC2),
    strokeColor: Color(0xFFE2CCFF),
    iconType: 'weekend',
    innerTubeKeys: ['Weekend', 'Party'],
  ),
  MoodDefinition(
    title: 'Wellbeing',
    color: Color(0xFF36A98A),
    strokeColor: Color(0xFFC6F7E6),
    iconType: 'wellbeing',
    innerTubeKeys: ['Wellbeing', 'Relax'],
  ),
  MoodDefinition(
    title: 'Work',
    color: Color(0xFF3E63C9),
    strokeColor: Color(0xFFC4D2FF),
    iconType: 'work',
    innerTubeKeys: ['Work', 'Focus'],
  ),
];

/// Reusable Mood Card matching BitChord's flat-color + pale-outline emblem style,
/// with top-right Wavify wave badge and title label below.
class MoodCard extends StatelessWidget {
  final MoodDefinition mood;
  final double? size;
  final bool isLoading;
  final VoidCallback onTap;

  const MoodCard({
    super.key,
    required this.mood,
    this.size,
    this.isLoading = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBox = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: mood.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
          width: 0.6,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _MoodLineArtPainter(
                  iconType: mood.iconType,
                  color: mood.strokeColor,
                ),
              ),
            ),
            const Positioned(
              top: 8,
              right: 8,
              child: WavifyLogo(size: 14, color: Colors.white),
            ),
            if (isLoading)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.35),
                  child: const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return ApplePressable(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (size != null)
            cardBox
          else
            AspectRatio(aspectRatio: 1.0, child: cardBox),
          const SizedBox(height: 8),
          Text(
            mood.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Standalone line-art emblem widget for any mood iconType.
class MoodLineArtIcon extends StatelessWidget {
  final String iconType;
  final double size;
  final Color color;

  const MoodLineArtIcon({
    super.key,
    required this.iconType,
    this.size = 76,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _MoodLineArtPainter(iconType: iconType, color: color),
    );
  }
}

/// Normalized 0..1 coordinate frame centered at 70% of the square card.
class _EmblemFrame {
  final double left;
  final double top;
  final double side;

  const _EmblemFrame(this.left, this.top, this.side);

  double x(double f) => left + side * f;
  double y(double f) => top + side * f;
  Offset at(double fx, double fy) => Offset(x(fx), y(fy));
  Offset get center => Offset(x(0.5), y(0.5));
}

class _MoodLineArtPainter extends CustomPainter {
  final String iconType;
  final Color color;

  const _MoodLineArtPainter({required this.iconType, required this.color});

  static const double _tau = 2.0 * math.pi;

  double _edgeFade(double share) {
    if (share > 0.85) return ((1.0 - share) / 0.15).clamp(0.0, 1.0);
    if (share < 0.15) return (share / 0.15).clamp(0.0, 1.0);
    return 1.0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final side = math.min(w, h) * 0.70;
    final f = _EmblemFrame((w - side) / 2.0, (h - side) / 2.0, side);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (iconType) {
      case 'energy':
        const pts = [
          (0.486, 0.123),
          (0.886, 0.123),
          (0.532, 0.509),
          (0.877, 0.509),
          (0.114, 0.895),
          (0.409, 0.614),
          (0.105, 0.614),
        ];
        final bolt = Path()..moveTo(f.x(pts[0].$1), f.y(pts[0].$2));
        for (int i = 1; i < pts.length; i++) {
          bolt.lineTo(f.x(pts[i].$1), f.y(pts[i].$2));
        }
        bolt.close();
        canvas.drawPath(bolt, paint);
        break;

      case 'relax':
        const stones = [
          (0.17, 0.44, 0.18),
          (0.38, 0.68, 0.28),
          (0.66, 0.84, 0.36),
        ];
        for (final (cy, sw, sh) in stones) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(f.x(0.5), f.y(cy)),
              width: side * sw,
              height: side * sh,
            ),
            paint,
          );
        }
        break;

      case 'feelingBlue':
        const turns = 5.5;
        const steps = 320;
        final spiral = Path();
        for (int k = 0; k <= steps; k++) {
          final t = k / steps;
          final angle = math.pi + t * turns * _tau;
          final rx = 0.38 * (1.0 - 0.72 * t);
          final ry = 0.075 * (1.0 - 0.55 * t);
          final x = f.x(0.5 + rx * math.cos(angle));
          final y = f.y(0.10 + 0.78 * t + ry * math.sin(angle));
          if (k == 0) {
            spiral.moveTo(x, y);
          } else {
            spiral.lineTo(x, y);
          }
        }
        canvas.drawPath(spiral, paint);
        break;

      case 'feelGood':
        final star = Path()
          ..moveTo(f.x(0.5), f.y(0.06))
          ..quadraticBezierTo(f.x(0.56), f.y(0.44), f.x(0.94), f.y(0.5))
          ..quadraticBezierTo(f.x(0.56), f.y(0.56), f.x(0.5), f.y(0.94))
          ..quadraticBezierTo(f.x(0.44), f.y(0.56), f.x(0.06), f.y(0.5))
          ..quadraticBezierTo(f.x(0.44), f.y(0.44), f.x(0.5), f.y(0.06))
          ..close();
        canvas.drawPath(star, paint);
        break;

      case 'focus':
        for (int i = 0; i < 4; i++) {
          final share = (i + 1) / 4.0;
          final ringPaint = Paint()
            ..color = color.withValues(alpha: _edgeFade(share))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0;
          canvas.drawCircle(f.center, side * 0.5 * share, ringPaint);
        }
        break;

      case 'heartbreak':
        final heart = _buildHeartPath(f);
        _drawDashedPath(
          canvas,
          heart,
          paint,
          dashLength: side * 0.075,
          gapLength: side * 0.055,
        );
        break;

      case 'love':
        canvas.drawPath(_buildHeartPath(f), paint);
        break;

      case 'afterHours':
        final disc = Path()
          ..addOval(Rect.fromCircle(center: f.at(0.42, 0.52), radius: side * 0.34));
        final bite = Path()
          ..addOval(
            Rect.fromCircle(
              center: f.at(0.42 + 0.34 * 0.5, 0.52 - 0.34 * 0.3),
              radius: side * 0.34 * 0.88,
            ),
          );
        final crescent = Path.combine(PathOperation.difference, disc, bite);
        canvas.drawPath(crescent, paint);
        const sparkles = [
          (0.80, 0.22, 0.07),
          (0.86, 0.58, 0.05),
          (0.68, 0.82, 0.04),
        ];
        for (final (sx, sy, sr) in sparkles) {
          _drawSparkle(canvas, f.at(sx, sy), side * sr, paint);
        }
        break;

      case 'aloneTime':
        final center = f.at(0.5, 0.55);
        for (int i = 0; i < 4; i++) {
          final share = (i + 0.2) / 4.0;
          final rx = side * 0.5 * share;
          final ripplePaint = Paint()
            ..color = color.withValues(alpha: _edgeFade(share))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0;
          canvas.drawOval(
            Rect.fromCenter(center: center, width: rx * 2.0, height: rx * 0.84),
            ripplePaint,
          );
        }
        break;

      case 'chill':
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(f.left, f.top, side, side));
        for (int row = 0; row < 3; row++) {
          const baseYs = [0.32, 0.50, 0.68];
          final y = baseYs[row];
          final wave = Path();
          for (int k = 0; k <= 80; k++) {
            final u = k / 80.0;
            final py = y + 0.05 * math.sin(_tau * (u / 0.33 - row * 0.15));
            if (k == 0) {
              wave.moveTo(f.x(u), f.y(py));
            } else {
              wave.lineTo(f.x(u), f.y(py));
            }
          }
          canvas.drawPath(wave, paint);
        }
        canvas.restore();
        break;

      case 'commuting':
        canvas.drawLine(f.at(0.06, 0.95), f.at(0.44, 0.14), paint);
        canvas.drawLine(f.at(0.94, 0.95), f.at(0.56, 0.14), paint);
        canvas.drawLine(f.at(0.15, 0.14), f.at(0.85, 0.14), paint);
        for (int k = 0; k < 5; k++) {
          final u = k / 5.0;
          final y0 = 0.18 + 0.77 * u * u;
          final y1 = (y0 + 0.02 + 0.08 * u).clamp(0.0, 0.95);
          final dashPaint = Paint()
            ..color = color.withValues(alpha: _edgeFade(u))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(f.at(0.5, y0), f.at(0.5, y1), dashPaint);
        }
        break;

      case 'eatingCooking':
        final bowl = Path()
          ..addArc(
            Rect.fromLTRB(f.x(0.12), f.y(0.25), f.x(0.88), f.y(0.95)),
            0.0,
            math.pi,
          );
        canvas.drawPath(bowl, paint);
        canvas.drawLine(f.at(0.05, 0.6), f.at(0.95, 0.6), paint);
        const xs = [0.36, 0.5, 0.64];
        for (int idx = 0; idx < xs.length; idx++) {
          final rise = (idx / 3.0 + 0.2) % 1.0;
          final steam = Path();
          for (int k = 0; k <= 30; k++) {
            final u = k / 30.0;
            final px = xs[idx] + 0.035 * math.sin(_tau * (u * 1.2 + rise));
            final py = 0.5 - 0.3 * u - 0.1 * rise;
            if (k == 0) {
              steam.moveTo(f.x(px), f.y(py));
            } else {
              steam.lineTo(f.x(px), f.y(py));
            }
          }
          final steamPaint = Paint()
            ..color = color.withValues(alpha: math.sin(math.pi * rise).clamp(0.25, 1.0))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round;
          canvas.drawPath(steam, steamPaint);
        }
        break;

      case 'evening':
        const horizon = 0.62;
        canvas.save();
        canvas.clipRect(
          Rect.fromLTRB(f.left - side, f.top - side, f.x(2.0), f.y(horizon)),
        );
        canvas.drawCircle(f.at(0.5, horizon - 0.02), side * 0.26, paint);
        canvas.restore();
        canvas.drawLine(f.at(0.04, horizon), f.at(0.96, horizon), paint);
        canvas.drawLine(f.at(0.2, horizon + 0.11), f.at(0.8, horizon + 0.11), paint);
        canvas.drawLine(f.at(0.36, horizon + 0.22), f.at(0.64, horizon + 0.22), paint);
        break;

      case 'fitness':
        const tracePts = [
          (0.0, 0.55),
          (0.28, 0.55),
          (0.36, 0.42),
          (0.44, 0.76),
          (0.52, 0.18),
          (0.6, 0.84),
          (0.67, 0.55),
          (1.0, 0.55),
        ];
        final trace = Path()..moveTo(f.x(tracePts[0].$1), f.y(tracePts[0].$2));
        for (int i = 1; i < tracePts.length; i++) {
          trace.lineTo(f.x(tracePts[i].$1), f.y(tracePts[i].$2));
        }
        final basePaint = Paint()
          ..color = color.withValues(alpha: 0.30)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(trace, basePaint);
        for (final metric in trace.computeMetrics()) {
          final len = metric.length;
          final head = 0.55 * 1.4 * len;
          final seg = metric.extractPath(
            (head - 0.45 * len).clamp(0.0, len),
            head.clamp(0.0, len),
          );
          canvas.drawPath(seg, paint);
        }
        break;

      case 'gaming':
        for (final sq in [0.9, 0.62, 0.34]) {
          canvas.drawRect(
            Rect.fromCenter(center: f.center, width: side * sq, height: side * sq),
            paint,
          );
        }
        break;

      case 'home':
        const housePts = [
          (0.5, 0.1),
          (0.94, 0.5),
          (0.82, 0.5),
          (0.82, 0.92),
          (0.18, 0.92),
          (0.18, 0.5),
          (0.06, 0.5),
        ];
        final house = Path()..moveTo(f.x(housePts[0].$1), f.y(housePts[0].$2));
        for (int i = 1; i < housePts.length; i++) {
          house.lineTo(f.x(housePts[i].$1), f.y(housePts[i].$2));
        }
        house.close();
        canvas.drawPath(house, paint);
        canvas.drawRect(
          Rect.fromLTWH(f.x(0.41), f.y(0.66), side * 0.18, side * 0.26),
          paint,
        );
        final winRect = Rect.fromLTWH(f.x(0.27), f.y(0.56), side * 0.1, side * 0.1);
        canvas.drawRect(
          winRect,
          Paint()..color = color.withValues(alpha: 0.35),
        );
        canvas.drawRect(winRect, paint);
        break;

      case 'morning':
        const horizon = 0.72;
        final sun = f.at(0.5, horizon - 0.03);
        canvas.save();
        canvas.clipRect(
          Rect.fromLTRB(f.left - side, f.top - side, f.x(2.0), f.y(horizon)),
        );
        canvas.drawCircle(sun, side * 0.2, paint);
        for (int k = 0; k < 9; k++) {
          final angle = math.pi + (k + 0.5) * math.pi / 9.0;
          canvas.drawLine(
            Offset(sun.dx + side * 0.28 * math.cos(angle), sun.dy + side * 0.28 * math.sin(angle)),
            Offset(sun.dx + side * 0.38 * math.cos(angle), sun.dy + side * 0.38 * math.sin(angle)),
            paint,
          );
        }
        canvas.restore();
        canvas.drawLine(f.at(0.04, horizon), f.at(0.96, horizon), paint);
        break;

      case 'motivation':
        for (int k = 0; k < 3; k++) {
          final u = (k / 3.0 + 0.15) % 1.0;
          final y = 0.82 - 0.66 * u;
          final chev = Path()
            ..moveTo(f.x(0.22), f.y(y + 0.17))
            ..lineTo(f.x(0.5), f.y(y))
            ..lineTo(f.x(0.78), f.y(y + 0.17));
          final chevPaint = Paint()
            ..color = color.withValues(alpha: math.sin(math.pi * u).clamp(0.35, 1.0))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round;
          canvas.drawPath(chev, chevPaint);
        }
        break;

      case 'outdoors':
        const ridgePts = [
          (0.02, 0.86),
          (0.36, 0.36),
          (0.55, 0.62),
          (0.7, 0.44),
          (0.98, 0.86),
        ];
        final ridge = Path()..moveTo(f.x(ridgePts[0].$1), f.y(ridgePts[0].$2));
        for (int i = 1; i < ridgePts.length; i++) {
          ridge.lineTo(f.x(ridgePts[i].$1), f.y(ridgePts[i].$2));
        }
        canvas.drawPath(ridge, paint);
        canvas.drawLine(f.at(0.02, 0.86), f.at(0.98, 0.86), paint);
        canvas.drawCircle(f.at(0.78, 0.2), side * 0.09, paint);
        break;

      case 'party':
        const stars = [
          (0.24, 0.24, 0.14),
          (0.72, 0.18, 0.11),
          (0.52, 0.50, 0.17),
          (0.20, 0.72, 0.10),
          (0.80, 0.66, 0.13),
          (0.56, 0.88, 0.08),
        ];
        for (final (sx, sy, sr) in stars) {
          _drawFivePointStar(canvas, f.at(sx, sy), side * sr, paint);
        }
        break;

      case 'sleep':
        final eyeArc = Path()
          ..addArc(
            Rect.fromLTRB(f.x(0.12), f.y(0.2), f.x(0.88), f.y(0.66)),
            10 * math.pi / 180.0,
            160 * math.pi / 180.0,
          );
        canvas.drawPath(eyeArc, paint);
        for (int k = 0; k < 5; k++) {
          final angle = (30.0 + k * 30.0) * math.pi / 180.0;
          final base = Offset(
            f.x(0.5 + 0.38 * math.cos(angle)),
            f.y(0.43 + 0.23 * math.sin(angle)),
          );
          final tip = Offset(
            base.dx + side * 0.08 * math.cos(angle),
            base.dy + side * 0.1 * math.sin(angle),
          );
          canvas.drawLine(base, tip, paint);
        }
        break;

      case 'social':
        canvas.drawCircle(f.at(0.5 - 0.12, 0.5), side * 0.27, paint);
        canvas.drawCircle(f.at(0.5 + 0.12, 0.5), side * 0.27, paint);
        break;

      case 'sports':
        final r = side * 0.44;
        canvas.drawCircle(f.center, r, paint);
        canvas.save();
        canvas.clipPath(
          Path()..addOval(Rect.fromCircle(center: f.center, radius: r)),
        );
        canvas.drawCircle(
          Offset(f.center.dx - r * 1.25, f.center.dy),
          r * 0.95,
          paint,
        );
        canvas.drawCircle(
          Offset(f.center.dx + r * 1.25, f.center.dy),
          r * 0.95,
          paint,
        );
        canvas.restore();
        break;

      case 'summertime':
        canvas.drawCircle(f.center, side * 0.22, paint);
        for (int k = 0; k < 12; k++) {
          final angle = k * _tau / 12.0;
          canvas.drawLine(
            Offset(
              f.center.dx + side * 0.31 * math.cos(angle),
              f.center.dy + side * 0.31 * math.sin(angle),
            ),
            Offset(
              f.center.dx + side * 0.46 * math.cos(angle),
              f.center.dy + side * 0.46 * math.sin(angle),
            ),
            paint,
          );
        }
        break;

      case 'holiday':
        for (int k = 0; k < 6; k++) {
          final angle = k * _tau / 6.0;
          final dx = math.cos(angle);
          final dy = math.sin(angle);
          Offset pt(double d) =>
              Offset(f.center.dx + side * d * dx, f.center.dy + side * d * dy);
          canvas.drawLine(f.center, pt(0.46), paint);
          for (final d in [0.22, 0.34]) {
            final base = pt(d);
            for (final turn in [-0.785, 0.785]) {
              final a = angle + turn;
              canvas.drawLine(
                base,
                Offset(
                  base.dx + side * 0.1 * math.cos(a),
                  base.dy + side * 0.1 * math.sin(a),
                ),
                paint,
              );
            }
          }
        }
        break;

      case 'weekend':
        canvas.drawCircle(f.center, side * 0.46, paint);
        canvas.drawCircle(f.center, side * 0.16, paint);
        canvas.drawCircle(
          f.center,
          side * 0.025,
          Paint()..color = color,
        );
        for (final r in [0.36, 0.27]) {
          final box = Rect.fromCircle(center: f.center, radius: side * r);
          canvas.drawArc(box, 200 * math.pi / 180.0, 70 * math.pi / 180.0, false, paint);
          canvas.drawArc(box, 20 * math.pi / 180.0, 70 * math.pi / 180.0, false, paint);
        }
        break;

      case 'wellbeing':
        final base = f.at(0.5, 0.84);
        for (final angleDeg in [-62.0, -31.0, 0.0, 31.0, 62.0]) {
          canvas.save();
          canvas.translate(base.dx, base.dy);
          canvas.rotate(angleDeg * math.pi / 180.0);
          canvas.translate(-base.dx, -base.dy);
          final petal = Path()
            ..moveTo(base.dx, base.dy)
            ..quadraticBezierTo(f.x(0.66), f.y(0.52), f.x(0.5), f.y(0.14))
            ..quadraticBezierTo(f.x(0.34), f.y(0.52), base.dx, base.dy);
          canvas.drawPath(petal, paint);
          canvas.restore();
        }
        break;

      case 'work':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(f.x(0.16), f.y(0.18), side * 0.68, side * 0.48),
            Radius.circular(side * 0.03),
          ),
          paint,
        );
        canvas.drawLine(f.at(0.04, 0.78), f.at(0.96, 0.78), paint);
        canvas.drawLine(f.at(0.16, 0.66), f.at(0.04, 0.78), paint);
        canvas.drawLine(f.at(0.84, 0.66), f.at(0.96, 0.78), paint);
        final typed = 0.28 + 0.36 * (0.6 * 1.25).clamp(0.0, 1.0);
        canvas.drawLine(f.at(0.28, 0.36), f.at(0.64, 0.36), paint);
        canvas.drawLine(f.at(0.28, 0.48), f.at(typed, 0.48), paint);
        canvas.drawLine(f.at(typed + 0.04, 0.43), f.at(typed + 0.04, 0.53), paint);
        break;
    }
  }

  /// Two round lobes and straight sides down to a point.
  Path _buildHeartPath(_EmblemFrame f) {
    const r = 0.24;
    const sqrt2Inv = 0.70710678;
    return Path()
      ..moveTo(f.x(0.5), f.y(0.92))
      ..lineTo(f.x(0.28 - r * sqrt2Inv), f.y(0.30 + r * sqrt2Inv))
      ..arcTo(
        Rect.fromLTRB(f.x(0.28 - r), f.y(0.30 - r), f.x(0.28 + r), f.y(0.30 + r)),
        135 * math.pi / 180.0,
        195 * math.pi / 180.0,
        false,
      )
      ..arcTo(
        Rect.fromLTRB(f.x(0.72 - r), f.y(0.30 - r), f.x(0.72 + r), f.y(0.30 + r)),
        210 * math.pi / 180.0,
        195 * math.pi / 180.0,
        false,
      )
      ..close();
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dashLength,
    required double gapLength,
  }) {
    for (final metric in path.computeMetrics()) {
      double dist = 0.0;
      while (dist < metric.length) {
        final end = math.min(dist + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dashLength + gapLength;
      }
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double r, Paint paint) {
    final p = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx + r * 0.12, center.dy - r * 0.12, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx + r * 0.12, center.dy + r * 0.12, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx - r * 0.12, center.dy + r * 0.12, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx - r * 0.12, center.dy - r * 0.12, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(p, paint);
  }

  void _drawFivePointStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    final innerR = r * 0.45;
    for (int i = 0; i < 10; i++) {
      final angle = i * math.pi / 5.0 - math.pi / 2.0;
      final rad = i.isEven ? r : innerR;
      final x = center.dx + rad * math.cos(angle);
      final y = center.dy + rad * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MoodLineArtPainter oldDelegate) =>
      oldDelegate.iconType != iconType || oldDelegate.color != color;
}
