import 'package:flutter_test/flutter_test.dart';
import 'package:snip/models/report.dart';
import 'package:snip/core/csv.dart';

void main() {
  test('reportCsv writes daily rows and breakdown rows with CRLF', () {
    final report = Report(
      start: DateTime.utc(2024, 1, 1),
      daily: const [1, 2],
      total: 3,
      previous: 0,
      breakdown: const {
        BreakdownKey.links: [Count(name: 'abc', count: 1)],
        BreakdownKey.referrers: [Count(name: '', count: 2)],
      },
      recent: const [],
    );
    final expected = [
      '"Metric","Label","Clicks"',
      '"UTC day","2024-01-01","1"',
      '"UTC day","2024-01-02","2"',
      '"Top links","/s/abc","1"',
      '"Referrers","Direct or unknown","2"',
    ].join('\r\n');
    expect(reportCsv(report), expected);
  });

  test('reportCsv quotes values and protects against spreadsheet formulas', () {
    final report = Report(
      start: DateTime.utc(2024, 1, 1),
      daily: const [],
      total: 0,
      previous: 0,
      breakdown: const {
        BreakdownKey.cities: [
          Count(name: '=HYPERLINK("x")', count: 1),
          Count(name: '+1+1', count: 2),
          Count(name: '@cmd', count: 3),
          Count(name: '-2', count: 4),
          Count(name: '  =x', count: 5),
          Count(name: 'say "hi"', count: 6),
        ],
      },
      recent: const [],
    );
    final lines = reportCsv(report).split('\r\n');
    expect(lines[0], '"Metric","Label","Clicks"');
    expect(lines[1], '"Cities","\'=HYPERLINK(""x"")","1"');
    expect(lines[2], '"Cities","\'+1+1","2"');
    expect(lines[3], '"Cities","\'@cmd","3"');
    expect(lines[4], '"Cities","\'-2","4"');
    expect(lines[5], '"Cities","\'  =x","5"');
    expect(lines[6], '"Cities","say ""hi""","6"');
  });

  test('reportCsv dates use the UTC day', () {
    final report = Report(
      start: DateTime.parse('2024-01-01T23:00:00-05:00').toUtc(),
      daily: const [7],
      total: 7,
      previous: 0,
      breakdown: const {},
      recent: const [],
    );
    expect(
      reportCsv(report),
      ['"Metric","Label","Clicks"', '"UTC day","2024-01-02","7"'].join('\r\n'),
    );
  });
}
