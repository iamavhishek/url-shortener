import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'spark.dart';

/// Clicks per day. Slide a finger along it to read any day.
class ClicksChart extends StatefulWidget {
  const ClicksChart({
    super.key,
    required this.daily,
    required this.labelFor,
    required this.summary,
  });

  final List<int> daily;

  /// The date of a day, by its place in [daily].
  final String Function(int index) labelFor;

  /// What a screen reader says instead of the picture.
  final String summary;

  @override
  State<ClicksChart> createState() => _ClicksChartState();
}

class _ClicksChartState extends State<ClicksChart> {
  int? _picked;

  int get _last => widget.daily.length - 1;

  void _pick(double x, double width) {
    final at = (x / width * _last).round().clamp(0, _last);
    if (at == _picked) return;
    HapticFeedback.selectionClick();
    setState(() => _picked = at);
  }

  void _release() => setState(() => _picked = null);

  @override
  Widget build(BuildContext context) {
    final daily = widget.daily;
    // A shorter report can arrive while a finger rests on a later day.
    final picked = _picked != null && _picked! <= _last ? _picked : null;
    return Semantics(
      label: widget.summary,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            final size = Size(box.maxWidth, 180);
            final peak = math.max(daily.reduce(math.max), 1) * 1.08;
            Offset at(int i) => Offset(
              _last == 0 ? size.width : i / _last * size.width,
              size.height * (1 - daily[i] / peak),
            );
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (tap) => _pick(tap.localPosition.dx, size.width),
              onTapUp: (_) => _release(),
              onHorizontalDragStart: (drag) =>
                  _pick(drag.localPosition.dx, size.width),
              onHorizontalDragUpdate: (drag) =>
                  _pick(drag.localPosition.dx, size.width),
              onHorizontalDragEnd: (_) => _release(),
              onHorizontalDragCancel: _release,
              child: SizedBox(
                height: size.height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomPaint(
                      size: size,
                      painter: _ChartPainter(
                        points: [for (var i = 0; i <= _last; i++) at(i)],
                        average:
                            size.height *
                            (1 -
                                daily.fold(0, (a, b) => a + b) /
                                    daily.length /
                                    peak),
                        picked: picked,
                        tone: context.tone,
                      ),
                    ),
                    if (picked != null)
                      Positioned(
                        left: at(picked).dx,
                        top: -18,
                        // Slides along with the finger and never leaves the chart.
                        child: FractionalTranslation(
                          translation: Offset(-at(picked).dx / size.width, 0),
                          child: _Tip(
                            day: widget.labelFor(picked),
                            count: daily[picked],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({required this.day, required this.count});

  final String day;
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: context.tone.text,
      borderRadius: BorderRadius.circular(controlRadius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          day,
          style: context.styles.tiny.copyWith(color: context.tone.onAccent2),
        ),
        Text(
          '$count ${count == 1 ? 'click' : 'clicks'}',
          style: context.styles.label.copyWith(color: context.tone.surface),
        ),
      ],
    ),
  );
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.points,
    required this.average,
    required this.picked,
    required this.tone,
  });

  final List<Offset> points;
  final double average;
  final int? picked;
  final Tone tone;

  @override
  void paint(Canvas canvas, Size size) {
    final dash = Paint()
      ..color = tone.mute
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawLine(
        Offset(x, average),
        Offset(math.min(x + 3, size.width), average),
        dash,
      );
    }
    if (picked != null) {
      canvas.drawLine(
        Offset(points[picked!].dx, 0),
        Offset(points[picked!].dx, size.height),
        Paint()
          ..color = tone.line2
          ..strokeWidth = 1,
      );
    }
    paintTrend(canvas, size, points, width: 2, color: tone.data);
    final dot = points[picked ?? points.length - 1];
    canvas
      ..drawCircle(dot, 6, Paint()..color = tone.data)
      ..drawCircle(dot, 5, Paint()..color = tone.surface)
      ..drawCircle(dot, 3.5, Paint()..color = tone.data);
  }

  @override
  bool shouldRepaint(_ChartPainter old) => true;
}
