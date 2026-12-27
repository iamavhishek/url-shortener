import 'package:flutter_test/flutter_test.dart';
import 'package:snip/core/curve.dart';

void main() {
  test('the curve passes every point and stays within neighbouring values', () {
    const values = [0, 0, 8, 3, 3, 40, 1];
    final segments = curve([
      for (var x = 0; x < values.length; x++)
        Offset(x.toDouble(), values[x].toDouble()),
    ]);
    expect(segments.length, values.length - 1);
    for (var i = 0; i < segments.length; i++) {
      final segment = segments[i];
      expect(segment.to, Offset((i + 1).toDouble(), values[i + 1].toDouble()));
      final low =
          (values[i] < values[i + 1] ? values[i] : values[i + 1]) - 1e-9;
      final high =
          (values[i] > values[i + 1] ? values[i] : values[i + 1]) + 1e-9;
      expect(segment.c1.dy, inInclusiveRange(low, high), reason: 'segment $i');
      expect(segment.c2.dy, inInclusiveRange(low, high), reason: 'segment $i');
    }
  });

  test('fewer than two points gives an empty list', () {
    expect(curve(const []), isEmpty);
    expect(curve(const [Offset(1, 2)]), isEmpty);
  });
}
