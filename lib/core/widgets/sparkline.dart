import 'package:flutter/material.dart';

class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.points, required this.color, this.fill = false, this.strokeWidth = 1.6});

  final List<int> points;
  final Color color;
  final bool fill;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _SparklinePainter(points: points, color: color, fill: fill, strokeWidth: strokeWidth),
        size: Size.infinite,
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.points, required this.color, required this.fill, required this.strokeWidth});

  final List<int> points;
  final Color color;
  final bool fill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || size.isEmpty) return;
    var low = points.first;
    var high = points.first;
    for (final value in points) {
      if (value < low) low = value;
      if (value > high) high = value;
    }
    final range = (high - low) == 0 ? 1 : high - low;
    final stepX = size.width / (points.length - 1);
    final inset = strokeWidth;
    final usable = size.height - inset * 2;

    final line = Path();
    for (var i = 0; i < points.length; i++) {
      final x = i * stepX;
      final y = inset + usable - (points[i] - low) / range * usable;
      if (i == 0) {
        line.moveTo(x, y);
      } else {
        line.lineTo(x, y);
      }
    }

    if (fill) {
      final area = Path.from(line)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );
    }

    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final last = Offset((points.length - 1) * stepX, inset + usable - (points.last - low) / range * usable);
    canvas.drawCircle(last, strokeWidth * 1.6, Paint()..color = color);
    if (fill) canvas.drawCircle(last, strokeWidth * 4, Paint()..color = color.withValues(alpha: 0.25));
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      !identical(old.points, points) || old.color != color || old.fill != fill || old.strokeWidth != strokeWidth;
}
