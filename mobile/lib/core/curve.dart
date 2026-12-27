import 'dart:ui';

/// The monotone cubic control points through every point after the first.
List<({Offset c1, Offset c2, Offset to})> curve(List<Offset> points) {
  if (points.length < 2) return const [];
  final last = points.length - 1;

  double slope(int i) {
    final a = points[i];
    final b = points[i + 1];
    return (b.dy - a.dy) / (b.dx - a.dx);
  }

  double tangent(int i) {
    if (i == 0) return slope(0);
    if (i == last) return slope(last - 1);
    final before = slope(i - 1);
    final after = slope(i);
    // Flat at peaks and valleys keeps the line inside the data.
    return before * after <= 0 ? 0 : (2 * before * after) / (before + after);
  }

  final result = <({Offset c1, Offset c2, Offset to})>[];
  for (var i = 1; i < points.length; i++) {
    final prev = points[i - 1];
    final p = points[i];
    final third = (p.dx - prev.dx) / 3;
    result.add((
      c1: Offset(prev.dx + third, prev.dy + tangent(i - 1) * third),
      c2: Offset(p.dx - third, p.dy - tangent(i) * third),
      to: p,
    ));
  }
  return result;
}
