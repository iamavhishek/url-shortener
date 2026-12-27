import 'package:flutter_test/flutter_test.dart';
import 'package:snip/models/report.dart';
import 'package:snip/repo/sample_data.dart';

int sum(Iterable<int> values) => values.fold(0, (acc, n) => acc + n);

void main() {
  test('sample reports reconcile across links, dates and breakdowns', () {
    for (final days in [Days.week, Days.month, Days.quarter, Days.all]) {
      for (final exclude in [true, false]) {
        final report = sampleReport('', days, excludeBots: exclude);
        expect(report.daily.length, days == Days.all ? 180 : days.count);
        expect(sum(report.daily), report.total);
        expect(
          sum(
            demoLinks.map(
              (item) =>
                  sampleReport(item.code, days, excludeBots: exclude).total,
            ),
          ),
          report.total,
        );
        for (final MapEntry(:key, value: rows) in report.breakdown.entries) {
          // Only some clicks have to do with AI.
          if (key == BreakdownKey.assistants || key == BreakdownKey.aiBots) {
            continue;
          }
          expect(sum(rows.map((row) => row.count)), report.total);
        }
      }
    }
  });

  test('sample links are sample links with no creation time', () {
    expect(demoLinks, hasLength(5));
    for (final link in demoLinks) {
      expect(link.sample, isTrue);
      expect(link.created, isNull);
      expect(link.daily, hasLength(14));
      expect(link.clicks, greaterThan(0));
    }
  });

  test('sample report has the expected shape', () {
    final report = sampleReport('', Days.week, excludeBots: true);
    expect(report.recent, hasLength(25));
    expect(report.breakdown.keys.toSet(), containsAll(BreakdownKey.values));
    expect(report.breakdown[BreakdownKey.traffic]!.first.count, 0);
    expect(report.start.day, isNotNull);
    expect(report.recent.every((visit) => !visit.automated), isTrue);

    final withBots = sampleReport('', Days.week, excludeBots: false);
    expect(
      withBots.breakdown[BreakdownKey.traffic]!.first.count,
      greaterThan(0),
    );
    expect(withBots.recent[16].automated, isTrue);
    expect(withBots.recent[16].ai, 'ChatGPT');
    expect(report.breakdown[BreakdownKey.aiBots], isEmpty);
    expect(withBots.breakdown[BreakdownKey.aiBots], hasLength(3));
    expect(report.breakdown[BreakdownKey.assistants]!.map((row) => row.name), [
      'ChatGPT',
      'Perplexity',
      'Claude',
    ]);
    expect(withBots.total, greaterThan(report.total));
  });
}
