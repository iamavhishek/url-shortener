import '../models/link.dart';
import '../models/visit_record.dart';

const _visitWindow = Duration(minutes: 30);

({VisitRecord record, News? news}) nextVisit(
  VisitRecord? stored,
  List<Link> links,
  DateTime now,
) {
  final latest = <String, int>{
    for (final link in links) link.code: link.clicks,
  };

  final first =
      stored == null ||
      (latest.isNotEmpty &&
          !latest.keys.any((code) => stored.latest.containsKey(code)));

  final Map<String, int> baseline;
  final DateTime? baselineAt;
  if (first) {
    baseline = latest;
    baselineAt = null;
  } else if (now.difference(stored.at) > _visitWindow) {
    baseline = stored.latest;
    baselineAt = stored.at;
  } else {
    baseline = stored.baseline;
    baselineAt = stored.baselineAt;
  }

  final record = VisitRecord(
    at: now,
    baseline: baseline,
    baselineAt: baselineAt,
    latest: latest,
  );
  if (baselineAt == null) return (record: record, news: null);

  var clicks = 0;
  ({String code, int clicks})? top;
  for (final link in links) {
    final seen = baseline.containsKey(link.code) ? baseline[link.code]! : 0;
    final gain = link.clicks - seen;
    if (gain <= 0) continue;
    clicks += gain;
    if (top == null || gain > top.clicks) {
      top = (code: link.code, clicks: gain);
    }
  }
  return (
    record: record,
    news: News(since: baselineAt, clicks: clicks, top: top),
  );
}

/// Remembers a new link, so its first clicks count as news on the next visit.
VisitRecord withNewLink(VisitRecord stored, String code) => VisitRecord(
  at: stored.at,
  baseline: stored.baseline,
  baselineAt: stored.baselineAt,
  latest: {...stored.latest, code: 0},
);
