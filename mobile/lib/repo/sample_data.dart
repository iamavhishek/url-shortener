import 'dart:math' as math;

import '../models/link.dart';
import '../models/report.dart';

// Read-only sample data. No sample link points to a real redirect.
const _dayMs = 86400000;
final int _todayMs = (DateTime.now().millisecondsSinceEpoch ~/ _dayMs) * _dayMs;

const _projects = <({String code, String url, String title, int weight})>[
  (
    code: 'summer-sale',
    url: 'store.example/summer',
    title: 'Summer collection',
    weight: 38,
  ),
  (
    code: 'launch',
    url: 'studio.example/launch',
    title: 'Product launch',
    weight: 25,
  ),
  (
    code: 'newsletter',
    url: 'journal.example/weekly',
    title: 'Weekly digest',
    weight: 18,
  ),
  (
    code: 'book-demo',
    url: 'events.example/demo',
    title: 'Live demo',
    weight: 11,
  ),
  (
    code: 'pricing',
    url: 'studio.example/plans',
    title: 'Pricing guide',
    weight: 8,
  ),
];

const _series = [
  420,
  522,
  486,
  650,
  728,
  602,
  558,
  687,
  834,
  771,
  748,
  917,
  1024,
  845,
  701,
  816,
  894,
  1120,
  1195,
  1008,
  903,
  960,
  1129,
  1274,
  1160,
  1087,
  1242,
  1374,
  1516,
  1428,
];

final List<List<int>> _history = List.generate(180, (i) {
  final volume = _series[i % 30] * (i < 150 ? 0.67 + i / 900 : 1.0);
  return [
    for (var j = 0; j < _projects.length; j++)
      _round(
        ((volume * _projects[j].weight) / 100) *
            (1 + math.sin(i * 0.89 + j * 1.6) * 0.21),
      ),
  ];
});

final List<Link> demoLinks = [
  for (var j = 0; j < _projects.length; j++)
    Link(
      code: _projects[j].code,
      url: _projects[j].url,
      clicks: _sum(_history.map((day) => day[j])),
      created: null,
      daily: [for (final day in _history.sublist(_history.length - 14)) day[j]],
      sample: true,
    ),
];

const _places = <({String country, String region, String city})>[
  (country: 'United States', region: 'California', city: 'San Francisco'),
  (country: 'United Kingdom', region: 'England', city: 'London'),
  (country: 'India', region: 'Maharashtra', city: 'Mumbai'),
  (country: 'Germany', region: 'Berlin', city: 'Berlin'),
  (country: 'Canada', region: 'Ontario', city: 'Toronto'),
];

// Shown both as sites and as assistants, so the two lists agree.
const _chats = {
  'chatgpt.com': 'ChatGPT',
  'perplexity.ai': 'Perplexity',
  'claude.ai': 'Claude',
};

Report sampleReport(String code, Days days, {required bool excludeBots}) {
  final span = days == Days.all ? _history.length : days.count!;
  final index = demoLinks.indexWhere((link) => link.code == code);
  final periodStart = math.max(0, _history.length - span * 2);
  final period = [
    for (final day in _history.sublist(periodStart))
      [
        for (var i = 0; i < day.length; i++)
          if (index != -1 && index != i) 0 else day[i],
      ],
  ];
  final bots = [
    for (final day in period) _sum(day.map((n) => _round(n * 0.024))),
  ];
  final values = [
    for (final day in period)
      [
        for (final n in day)
          if (excludeBots) n - _round(n * 0.024) else n,
      ],
  ];
  final current = values.sublist(values.length - span);
  final daily = [for (final day in current) _sum(day)];
  final count = _sum(daily);

  // Allocate each link first so adding the drilldowns reproduces the overview.
  List<Count> split(List<String> names, List<int> Function(int shift) weights) {
    final counts = List<int>.filled(names.length, 0);
    for (var j = 0; j < demoLinks.length; j++) {
      final amount = _sum(current.map((day) => day[j]));
      final shares = _distribute(amount, names, weights(j * 3));
      for (var k = 0; k < names.length; k++) {
        for (final share in shares) {
          if (share.name == names[k]) {
            counts[k] += share.count;
            break;
          }
        }
      }
    }
    return _sorted([
      for (var k = 0; k < names.length; k++)
        Count(name: names[k], count: counts[k]),
    ]);
  }

  final links = <Count>[];
  for (var i = 0; i < demoLinks.length; i++) {
    final linkCount = _sum(current.map((day) => day[i]));
    if (linkCount != 0) {
      links.add(Count(name: demoLinks[i].code, count: linkCount));
    }
  }

  final breakdown = <BreakdownKey, List<Count>>{};
  breakdown[BreakdownKey.links] = links;
  breakdown[BreakdownKey.devices] = split(const [
    'Mobile',
    'Desktop',
    'Tablet',
  ], (shift) => [61 - shift, 31 + shift, 8]);
  breakdown[BreakdownKey.referrers] = split(const [
    'instagram.com',
    'google.com',
    '',
    'linkedin.com',
    'chatgpt.com',
    'perplexity.ai',
    'claude.ai',
  ], (shift) => [34 - shift, 25 + shift, 19, 10, 7, 3, 2]);
  breakdown[BreakdownKey.assistants] = [
    for (final site in breakdown[BreakdownKey.referrers]!)
      if (_chats[site.name] case final name?)
        Count(name: name, count: site.count),
  ];
  breakdown[BreakdownKey.sources] = split(const [
    'instagram',
    'newsletter',
    'search',
    'partner',
    '',
  ], (_) => [32, 28, 21, 13, 6]);
  breakdown[BreakdownKey.campaigns] = _distribute(
    count,
    [for (final link in links) link.name],
    [for (final link in links) link.count],
  );
  breakdown[BreakdownKey.browsers] = split(const [
    'Chrome',
    'Safari',
    'Firefox',
    'Edge',
  ], (_) => [54, 30, 11, 5]);
  breakdown[BreakdownKey.systems] = split(const [
    'iOS',
    'Android',
    'Windows',
    'macOS',
  ], (shift) => [36, 33 - shift, 18 + shift, 13]);
  final likelyBot = excludeBots ? 0 : _sum(bots.sublist(bots.length - span));
  breakdown[BreakdownKey.traffic] = [
    Count(name: 'Likely bot', count: likelyBot),
    Count(name: 'Other traffic', count: count - likelyBot),
  ];
  breakdown[BreakdownKey.aiBots] = excludeBots
      ? const []
      : _distribute(
          _round(likelyBot * 0.4),
          const ['ChatGPT', 'Claude', 'Perplexity'],
          const [5, 3, 2],
        );
  const placeKeys = [
    BreakdownKey.countries,
    BreakdownKey.regions,
    BreakdownKey.cities,
  ];
  for (var i = 0; i < placeKeys.length; i++) {
    breakdown[placeKeys[i]] = split([
      for (final place in _places)
        i == 0
            ? place.country
            : i == 1
            ? place.region
            : place.city,
    ], (_) => [41, 22, 17, 12, 8]);
  }

  final nowMs = DateTime.now().millisecondsSinceEpoch;
  const devices = ['Mobile', 'Desktop', 'Mobile', 'Tablet', 'Desktop'];
  final recent = <Visit>[];
  for (var i = 0; i < 25; i++) {
    final place = _places[(i * 7) % 5];
    final device = devices[i % 5];
    final link = links[i % links.length].name;
    final automated = !excludeBots && i == 16;
    final referrer = automated
        ? ''
        : breakdown[BreakdownKey.referrers]![i % 5].name;
    recent.add(
      Visit(
        code: link,
        time: DateTime.fromMillisecondsSinceEpoch(
          nowMs - (i * i * 7 + 2) * 1000,
          isUtc: true,
        ),
        referrer: referrer,
        source: breakdown[BreakdownKey.sources]![i % 5].name,
        campaign: link,
        device: device,
        browser: device == 'Tablet' ? 'Safari' : 'Chrome',
        os: device == 'Desktop'
            ? 'Windows'
            : device == 'Tablet'
            ? 'iOS'
            : 'Android',
        country: place.country,
        region: place.region,
        city: place.city,
        automated: automated,
        ai: automated ? 'ChatGPT' : _chats[referrer] ?? '',
      ),
    );
  }

  final previousValues = values.sublist(0, math.max(0, values.length - span));
  return Report(
    start: DateTime.fromMillisecondsSinceEpoch(
      _todayMs - (span - 1) * _dayMs,
      isUtc: true,
    ),
    daily: daily,
    total: count,
    previous: _sum(previousValues.map(_sum)),
    breakdown: breakdown,
    recent: recent,
  );
}

List<Count> _distribute(int count, List<String> names, List<int> weights) {
  final sum = _sum(weights);
  var remaining = count;
  final rows = <(int, Count)>[];
  for (var i = 0; i < names.length; i++) {
    final amount = i == names.length - 1
        ? remaining
        : ((count * weights[i]) / sum).floor();
    remaining -= amount;
    rows.add((i, Count(name: names[i], count: amount)));
  }
  rows.sort((a, b) {
    final byCount = b.$2.count.compareTo(a.$2.count);
    return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
  });
  return [for (final row in rows) row.$2];
}

List<Count> _sorted(List<Count> rows) {
  final indexed = [for (var i = 0; i < rows.length; i++) (i, rows[i])];
  indexed.sort((a, b) {
    final byCount = b.$2.count.compareTo(a.$2.count);
    return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
  });
  return [for (final row in indexed) row.$2];
}

int _round(num value) => (value + 0.5).floor();

int _sum(Iterable<int> values) {
  var total = 0;
  for (final value in values) {
    total += value;
  }
  return total;
}
