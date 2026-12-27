import 'package:flutter_test/flutter_test.dart';
import 'package:snip/models/link.dart';
import 'package:snip/models/report.dart';
import 'package:snip/state/tips.dart';

final now = DateTime.parse('2024-03-01T12:00:00.000Z').toUtc();

Link link(String code, int clicks, [List<int>? daily]) => Link(
  code: code,
  url: 'https://example.org/$code',
  clicks: clicks,
  created: now.subtract(const Duration(days: 30)),
  daily: (daily != null && daily.isNotEmpty) ? daily : List.filled(14, 0),
);

Link sample(String code, [List<int>? daily]) => Link(
  code: code,
  url: 'https://example.org/$code',
  clicks: 0,
  daily: (daily != null && daily.isNotEmpty) ? daily : List.filled(14, 0),
  sample: true,
);

Report report({
  DateTime? start,
  List<int>? daily,
  int total = 0,
  int previous = 0,
  Map<BreakdownKey, List<Count>>? breakdown,
  List<Visit>? recent,
}) => Report(
  start: start ?? DateTime.utc(2024, 2, 3),
  daily: daily ?? List.filled(28, 0),
  total: total,
  previous: previous,
  breakdown: breakdown ?? const {},
  recent: recent ?? const [],
);

void main() {
  test('week sums the last 7 entries and the 7 before', () {
    expect(week([]), (current: 0, previous: 0));
    expect(week([1, 2, 3]), (current: 6, previous: 0));
    final daily = [for (var i = 1; i <= 20; i++) i];
    expect(week(daily), (current: 119, previous: 70));
  });

  test('tips come back in weekday, source, device, quiet order', () {
    final daily = List<int>.filled(28, 0);
    daily[0] = 5; // Sunday
    daily[7] = 5;
    daily[14] = 5;
    daily[21] = 5;
    daily[1] = 1; // Monday
    final result = tips(
      report(
        start: DateTime.utc(2024, 1, 7), // Sunday
        daily: daily,
        total: 100,
        breakdown: const {
          BreakdownKey.referrers: [Count(name: 'google.com', count: 30)],
          BreakdownKey.devices: [Count(name: 'Mobile', count: 60)],
        },
      ),
      [link('quiet-one', 0)],
      now,
    );
    expect(result.map((tip) => tip.runtimeType).toList(), [
      WeekdayTip,
      SourceTip,
      DeviceTip,
      QuietTip,
    ]);
    expect(result[0], WeekdayTip(0, 20 / 21));
    expect(result[1], const SourceTip('google.com', 0.3));
    expect(result[2], const DeviceTip('Mobile', 0.6));
    expect(result[3], const QuietTip(['quiet-one']));
  });

  test('weekday tip needs 28 entries, 20 clicks, 2 weekdays and no tie', () {
    final start = DateTime.utc(2024, 1, 7); // Sunday
    List<int> week() {
      final daily = List<int>.filled(28, 0);
      daily[0] = 10;
      daily[1] = 10;
      return daily;
    }

    // Fewer than 28 entries.
    expect(
      tips(
        report(start: start, daily: week().sublist(1), total: 100),
        const [],
        now,
      ),
      isEmpty,
    );
    // At least 28 entries with exactly 20 clicks on two weekdays passes.
    final exactly20 = List<int>.filled(28, 0);
    exactly20[0] = 11;
    exactly20[1] = 9;
    final ok = tips(
      report(start: start, daily: exactly20, total: 100),
      const [],
      now,
    );
    expect(ok, [WeekdayTip(0, 11 / 20)]);

    // Below 20 clicks.
    final low = week();
    low[0] = 9;
    low[1] = 10;
    expect(
      tips(report(start: start, daily: low, total: 100), const [], now),
      isEmpty,
    );

    // Only one weekday has clicks.
    final oneDay = List<int>.filled(28, 0);
    oneDay[0] = 25;
    expect(
      tips(report(start: start, daily: oneDay, total: 100), const [], now),
      isEmpty,
    );

    // Tie for first place.
    final tie = List<int>.filled(28, 0);
    tie[0] = 15;
    tie[1] = 15;
    expect(
      tips(report(start: start, daily: tie, total: 100), const [], now),
      isEmpty,
    );
  });

  test('weekday tip ignores entries before the last 28 and aligns from report.start', () {
    final daily = List<int>.filled(35, 0);
    // Older week is pure noise.
    daily[0] = 500;
    // Last 28 start at index 7 (also Sunday).
    daily[7] = 20;
    daily[8] = 2;
    final result = tips(
      report(start: DateTime.utc(2024, 1, 7), daily: daily, total: 500),
      const [],
      now,
    );
    expect(result, [WeekdayTip(0, 20 / 22)]);
  });

  test(
    'source tip requires total of 10 and a 0.2 share, skipping empty names',
    () {
      expect(
        tips(
          report(
            total: 9,
            breakdown: const {
              BreakdownKey.referrers: [Count(name: 'google.com', count: 9)],
            },
          ),
          const [],
          now,
        ),
        isEmpty,
      );
      expect(
        tips(
          report(
            total: 10,
            breakdown: const {
              BreakdownKey.referrers: [Count(name: 'google.com', count: 2)],
            },
          ),
          const [],
          now,
        ),
        [const SourceTip('google.com', 0.2)],
      );
      expect(
        tips(
          report(
            total: 10,
            breakdown: const {
              BreakdownKey.referrers: [
                Count(name: '', count: 6),
                Count(name: 'google.com', count: 1),
              ],
            },
          ),
          const [],
          now,
        ),
        isEmpty,
      );
      expect(
        tips(
          report(
            total: 10,
            breakdown: const {
              BreakdownKey.referrers: [
                Count(name: '', count: 6),
                Count(name: 'google.com', count: 3),
              ],
            },
          ),
          const [],
          now,
        ),
        [const SourceTip('google.com', 0.3)],
      );
    },
  );

  test(
    'device tip requires total of 10, a 0.5 share and a known device name',
    () {
      expect(
        tips(
          report(
            total: 9,
            breakdown: const {
              BreakdownKey.devices: [Count(name: 'Mobile', count: 9)],
            },
          ),
          const [],
          now,
        ),
        isEmpty,
      );
      expect(
        tips(
          report(
            total: 10,
            breakdown: const {
              BreakdownKey.devices: [Count(name: 'Mobile', count: 5)],
            },
          ),
          const [],
          now,
        ),
        [const DeviceTip('Mobile', 0.5)],
      );
      expect(
        tips(
          report(
            total: 10,
            breakdown: const {
              BreakdownKey.devices: [Count(name: 'Mobile', count: 4)],
            },
          ),
          const [],
          now,
        ),
        isEmpty,
      );
      // Unknown and empty names are skipped rather than treated as the top device.
      expect(
        tips(
          report(
            total: 10,
            breakdown: const {
              BreakdownKey.devices: [
                Count(name: 'Unknown', count: 6),
                Count(name: '', count: 1),
                Count(name: 'Mobile', count: 4),
              ],
            },
          ),
          const [],
          now,
        ),
        isEmpty,
      );
      expect(
        tips(
          report(
            total: 10,
            breakdown: const {
              BreakdownKey.devices: [
                Count(name: 'Unknown', count: 6),
                Count(name: 'Mobile', count: 5),
              ],
            },
          ),
          const [],
          now,
        ),
        [const DeviceTip('Mobile', 0.5)],
      );
    },
  );

  test('quiet tip lists old zero-click links and ignores new, active and sample links', () {
    final atBoundary = Link(
      code: 'old',
      url: 'https://example.org/old',
      clicks: 0,
      created: now.subtract(const Duration(days: 14)),
      daily: List.filled(14, 0),
    );
    final tooNew = Link(
      code: 'new',
      url: 'https://example.org/new',
      clicks: 0,
      created: now
          .subtract(const Duration(days: 14))
          .add(const Duration(milliseconds: 1)),
      daily: List.filled(14, 0),
    );
    final active = Link(
      code: 'active',
      url: 'https://example.org/active',
      clicks: 4,
      created: now.subtract(const Duration(days: 30)),
      daily: const [0, 0, 4],
    );
    final result = tips(report(), [
      atBoundary,
      tooNew,
      active,
      sample('sample'),
    ], now);
    expect(result, [
      const QuietTip(['old']),
    ]);
    // No quiet links means no quiet tip at all.
    expect(tips(report(), [tooNew, active], now), isEmpty);
  });
}
