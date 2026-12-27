import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:snip/models/api_key.dart';
import 'package:snip/models/link.dart';
import 'package:snip/models/report.dart';
import 'package:snip/models/visit_record.dart';

void main() {
  test('Link.fromJson parses server links, which are never samples', () {
    final link = Link.fromJson({
      'code': 'abc',
      'url': 'https://example.org',
      'clicks': 12,
      'created': '2024-01-02T03:04:05.000Z',
      'daily': [0, 1, 2],
    });
    expect(link.code, 'abc');
    expect(link.url, 'https://example.org');
    expect(link.clicks, 12);
    expect(link.created, DateTime.utc(2024, 1, 2, 3, 4, 5));
    expect(link.created!.isUtc, isTrue);
    expect(link.daily, [0, 1, 2]);
    expect(link.sample, isFalse);
  });

  test('Days query and count', () {
    expect(Days.week.count, 7);
    expect(Days.month.count, 30);
    expect(Days.quarter.count, 90);
    expect(Days.all.count, isNull);
    expect(Days.week.query, '7');
    expect(Days.month.query, '30');
    expect(Days.quarter.query, '90');
    expect(Days.all.query, 'all');
  });

  test(
    'Report.fromJson parses breakdowns, ignores unknown keys and null lists',
    () {
      final report = Report.fromJson({
        'start': '2024-01-01T00:00:00.000Z',
        'daily': [1, 2, 3],
        'total': 6,
        'previous': 2,
        'breakdown': {
          'links': [
            {'name': 'abc', 'count': 4},
          ],
          'referrers': null,
          'notAKey': [
            {'name': 'x', 'count': 1},
          ],
        },
        'recent': [
          {
            'code': 'abc',
            'time': '2024-01-02T00:00:00.000Z',
            'referrer': 'google.com',
            'source': 'search',
            'campaign': 'c',
            'device': 'Mobile',
            'browser': 'Chrome',
            'os': 'Android',
            'country': 'India',
            'region': 'Maharashtra',
            'city': 'Mumbai',
            'automated': true,
          },
        ],
      });
      expect(report.start, DateTime.utc(2024, 1, 1));
      expect(report.start.isUtc, isTrue);
      expect(report.daily, [1, 2, 3]);
      expect(report.total, 6);
      expect(report.previous, 2);
      expect(report.breakdown.keys, [
        BreakdownKey.links,
        BreakdownKey.referrers,
      ]);
      expect(report.breakdown[BreakdownKey.links]!.single.name, 'abc');
      expect(report.breakdown[BreakdownKey.links]!.single.count, 4);
      expect(report.breakdown[BreakdownKey.referrers], isEmpty);
      expect(report.recent, hasLength(1));
      final visit = report.recent.single;
      expect(visit.code, 'abc');
      expect(visit.time, DateTime.utc(2024, 1, 2));
      expect(visit.time.isUtc, isTrue);
      expect(visit.referrer, 'google.com');
      expect(visit.source, 'search');
      expect(visit.campaign, 'c');
      expect(visit.device, 'Mobile');
      expect(visit.browser, 'Chrome');
      expect(visit.os, 'Android');
      expect(visit.country, 'India');
      expect(visit.region, 'Maharashtra');
      expect(visit.city, 'Mumbai');
      expect(visit.automated, isTrue);
    },
  );

  test('Report.fromJson treats null lists as empty', () {
    final report = Report.fromJson({
      'start': '2024-01-01T00:00:00.000Z',
      'daily': <int>[],
      'total': 0,
      'previous': 0,
      'breakdown': null,
      'recent': null,
    });
    expect(report.daily, isEmpty);
    expect(report.breakdown, isEmpty);
    expect(report.recent, isEmpty);
  });

  test('ApiKey.fromJson parses created and optional lastUsed', () {
    final key = ApiKey.fromJson({
      'id': 4,
      'name': 'CI',
      'prefix': 'snip_ab',
      'created': '2024-01-01T00:00:00.000Z',
      'lastUsed': null,
    });
    expect(key.id, 4);
    expect(key.name, 'CI');
    expect(key.prefix, 'snip_ab');
    expect(key.created, DateTime.utc(2024, 1, 1));
    expect(key.created.isUtc, isTrue);
    expect(key.lastUsed, isNull);
    expect(key.access, Access.full, reason: 'a server from before access');

    final used = ApiKey.fromJson({
      'id': 5,
      'name': 'Other',
      'prefix': 'snip_cd',
      'access': 'read_create',
      'created': '2024-01-01T00:00:00.000Z',
      'lastUsed': '2024-02-03T04:05:06.000Z',
    });
    expect(used.lastUsed, DateTime.utc(2024, 2, 3, 4, 5, 6));
    expect(used.access, Access.readCreate);
    expect(used.lastUsed!.isUtc, isTrue);
  });

  test('VisitRecord round-trips through toJson and tryParse', () {
    final record = VisitRecord(
      at: DateTime.utc(2024, 1, 1, 10),
      baseline: const {'a': 2},
      baselineAt: DateTime.utc(2024, 1, 1, 9),
      latest: const {'a': 5, 'constructor': 1},
    );
    final parsed = VisitRecord.tryParse(jsonEncode(record.toJson()))!;
    expect(parsed.at, record.at);
    expect(parsed.baseline, record.baseline);
    expect(parsed.baselineAt, record.baselineAt);
    expect(parsed.latest, record.latest);

    final first = VisitRecord(
      at: DateTime.utc(2024, 1, 1, 10),
      baseline: const {'a': 2},
      latest: const {'a': 2},
    );
    final parsedFirst = VisitRecord.tryParse(jsonEncode(first.toJson()))!;
    expect(parsedFirst.baselineAt, isNull);
  });

  test('tryParse ignores bad JSON and wrong shapes', () {
    for (final raw in [
      '{not json',
      'null',
      '[]',
      jsonEncode({'at': '2024-01-01T10:00:00.000Z', 'baseline': {}}),
      jsonEncode({
        'at': '2024-01-01T10:00:00.000Z',
        'baseline': {'a': '2'},
        'latest': {},
      }),
      jsonEncode({
        'at': '2024-01-01T10:00:00.000Z',
        'baseline': [],
        'latest': {},
      }),
      jsonEncode({'at': 1, 'baseline': {}, 'latest': {}}),
      jsonEncode({
        'at': '2024-01-01T10:00:00.000Z',
        'baseline': {},
        'baselineAt': 'x',
        'latest': {},
      }),
    ]) {
      expect(VisitRecord.tryParse(raw), isNull, reason: raw);
    }
  });

  test('News carries the optional top link', () {
    final news = News(
      since: DateTime.utc(2024),
      clicks: 3,
      top: (code: 'a', clicks: 3),
    );
    expect(news.since, DateTime.utc(2024));
    expect(news.clicks, 3);
    expect(news.top, (code: 'a', clicks: 3));
  });

  test(
    'a link says when it was blocked, and older answers mean it was not',
    () {
      const link = {'code': 'abc', 'url': 'https://example.org/', 'clicks': 0};
      expect(Link.fromJson(link).blocked, false);
      expect(Link.fromJson({...link, 'blocked': true}).blocked, true);
    },
  );
}
