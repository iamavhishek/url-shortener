import 'package:material_ui/material_ui.dart';

import '../../core/curve.dart';
import '../theme.dart';

/// Joins the points with a smooth line.
Path smoothPath(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  for (final (:c1, :c2, :to) in curve(points)) {
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, to.dx, to.dy);
  }
  return path;
}

/// Draws a line with a soft fill down to the bottom of [size].
void paintTrend(
  Canvas canvas,
  Size size,
  List<Offset> points, {
  double width = 1.75,
  required Color color,
}) {
  final line = smoothPath(points);
  final area = Path.from(line)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();
  canvas
    ..drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.14), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    )
    ..drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
}

/// A small two-week trend. The number beside it carries the meaning.
class Spark extends StatelessWidget {
  const Spark(this.values, {super.key, this.width = 72});

  final List<int> values;
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(width, 26),
      painter: _SparkPainter(values, context.tone),
    ),
  );
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.values, this.tone);

  final List<int> values;
  final Tone tone;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final peak = values.reduce((a, b) => a > b ? a : b);
    final base = size.height - 1;
    if (peak == 0) {
      canvas.drawLine(
        Offset(0, base),
        Offset(size.width, base),
        Paint()
          ..color = tone.line2
          ..strokeWidth = 1.5,
      );
      return;
    }
    paintTrend(
      canvas,
      size,
      [
        for (final (i, n) in values.indexed)
          Offset(
            i / (values.length - 1) * size.width,
            base - n / peak * (size.height - 3),
          ),
      ],
      width: 1.5,
      color: tone.data,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.values != values || old.tone != tone;
}
