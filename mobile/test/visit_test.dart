import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:snip/models/link.dart';
import 'package:snip/models/visit_record.dart';
import 'package:snip/state/visit.dart';

const minute = Duration(minutes: 1);

Link link(String code, int clicks) => Link(
  code: code,
  url: 'https://example.org/$code',
  clicks: clicks,
  created: DateTime.utc(2024, 1, 1),
  daily: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, clicks],
);

DateTime at(int ms) => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

void main() {
  test('first visit records the baseline without news', () {
    final now = at(1000000);
    final result = nextVisit(null, [link('a', 5)], now);
    expect(result.record.at, now);
    expect(result.record.baseline, {'a': 5});
    expect(result.record.baselineAt, isNull);
    expect(result.record.latest, {'a': 5});
    expect(result.news, isNull);
  });

  test('all-new links count as a first visit', () {
    final stored = VisitRecord(
      at: at(1000),
      baseline: {'old': 5},
      latest: {'old': 5},
    );
    final result = nextVisit(stored, [link('new', 3)], at(2000));
    expect(result.news, isNull);
    expect(result.record.baseline, {'new': 3});
    expect(result.record.latest, {'new': 3});
    expect(result.record.baselineAt, isNull);
    expect(result.record.at, at(2000));
  });

  test(
    'a reload within 30 minutes keeps the first-visit baseline and hides news',
    () {
      final stored = VisitRecord(
        at: at(1000),
        baseline: {'a': 5},
        latest: {'a': 5},
      );
      final now = at(1000 + 10 * minute.inMilliseconds);
      final result = nextVisit(stored, [link('a', 8)], now);
      expect(result.news, isNull);
      expect(result.record.baseline, {'a': 5});
      expect(result.record.baselineAt, isNull);
      expect(result.record.latest, {'a': 8});
      expect(result.record.at, now);
    },
  );

  test('exactly 30 minutes is still the same visit', () {
    final stored = VisitRecord(
      at: at(1000),
      baseline: {'a': 5},
      baselineAt: at(200),
      latest: {'a': 8},
    );
    final now = at(1000 + 30 * minute.inMilliseconds);
    final result = nextVisit(stored, [link('a', 9)], now);
    expect(result.record.baseline, {'a': 5});
    expect(result.record.baselineAt, at(200));
    expect(result.record.at, now);
    expect(result.news!.since, at(200));
    expect(result.news!.clicks, 4);
    expect(result.news!.top, (code: 'a', clicks: 4));
  });

  test('past 30 minutes starts a new visit and reports news since then', () {
    final stored = VisitRecord(
      at: at(1000),
      baseline: {'a': 5},
      latest: {'a': 8},
    );
    final now = at(1000 + 30 * minute.inMilliseconds + 1);
    final result = nextVisit(stored, [link('a', 11), link('b', 2)], now);
    expect(result.record.baseline, {'a': 8});
    expect(result.record.baselineAt, at(1000));
    expect(result.record.at, now);
    expect(result.record.latest, {'a': 11, 'b': 2});
    expect(result.news!.since, at(1000));
    expect(result.news!.clicks, 5);
    expect(result.news!.top, (code: 'a', clicks: 3));
  });

  test('deleted links do not count toward news and never go negative', () {
    final stored = VisitRecord(
      at: at(1000),
      baseline: {'gone': 20, 'a': 5},
      baselineAt: at(500),
      latest: {'gone': 20, 'a': 5},
    );
    final now = at(1000 + 10 * minute.inMilliseconds);
    final result = nextVisit(stored, [link('a', 6)], now);
    expect(result.record.baseline, {'gone': 20, 'a': 5});
    expect(result.record.baselineAt, at(500));
    expect(result.news!.since, at(500));
    expect(result.news!.clicks, 1);
    expect(result.news!.top, (code: 'a', clicks: 1));
  });

  test('new links count all their clicks and unchanged links give no top', () {
    final stored = VisitRecord(
      at: at(1000),
      baseline: {'a': 5},
      baselineAt: at(500),
      latest: {'a': 5},
    );
    final now = at(1000 + 10 * minute.inMilliseconds);
    final added = nextVisit(stored, [link('a', 5), link('b', 4)], now);
    expect(added.news!.since, at(500));
    expect(added.news!.clicks, 4);
    expect(added.news!.top, (code: 'b', clicks: 4));

    final unchanged = nextVisit(stored, [link('a', 5)], now);
    expect(unchanged.news!.since, at(500));
    expect(unchanged.news!.clicks, 0);
    expect(unchanged.news!.top, isNull);
  });

  test(
    'the top link is the one with the largest gain, and reloads keep news',
    () {
      final stored = VisitRecord(
        at: at(1000),
        baseline: {'a': 10, 'b': 10},
        baselineAt: at(500),
        latest: {'a': 10, 'b': 10},
      );
      final now = at(1000 + 5 * minute.inMilliseconds);
      final result = nextVisit(stored, [link('a', 12), link('b', 15)], now);
      expect(result.record.baseline, {'a': 10, 'b': 10});
      expect(result.record.baselineAt, at(500));
      expect(result.news!.since, at(500));
      expect(result.news!.clicks, 7);
      expect(result.news!.top, (code: 'b', clicks: 5));
    },
  );

  test('clicks on a first link are news on the next visit', () {
    final empty = nextVisit(null, [], at(1000)).record;
    final stored = withNewLink(empty, 'a');
    final result = nextVisit(stored, [
      link('a', 5),
    ], at(1000 + 31 * minute.inMilliseconds));
    expect(result.news!.since, at(1000));
    expect(result.news!.clicks, 5);
    expect(result.news!.top, (code: 'a', clicks: 5));
  });

  test('aliases that match built-in names are counted like any other', () {
    for (final code in ['constructor', '__proto__']) {
      final start = nextVisit(null, [link('a', 1)], at(1000)).record;
      final fresh = nextVisit(start, [
        link('a', 1),
        link(code, 3),
      ], at(1000 + 31 * minute.inMilliseconds));
      expect(fresh.news!.clicks, 3);
      final roundTripped = VisitRecord.tryParse(
        jsonEncode(fresh.record.toJson()),
      )!;
      final again = nextVisit(roundTripped, [
        link('a', 1),
        link(code, 4),
      ], at(1000 + 70 * minute.inMilliseconds));
      expect(again.news!.clicks, 1);
    }
  });
}
