import 'package:freezed_annotation/freezed_annotation.dart';

import '../models/link.dart';
import '../models/report.dart';

part 'tips.freezed.dart';

const _dayMs = 86400000;
const _fourteenDays = Duration(days: 14);

/// Something worth knowing about a report.
@freezed
sealed class Tip with _$Tip {
  /// The best day of the week. Sunday is 0.
  const factory Tip.weekday(int day, double share) = WeekdayTip;
  const factory Tip.source(String name, double share) = SourceTip;
  const factory Tip.device(String name, double share) = DeviceTip;

  /// Links that nobody clicked for two weeks.
  const factory Tip.quiet(List<String> codes) = QuietTip;
}

({int current, int previous}) week(List<int> daily) {
  final len = daily.length;
  final currentStart = len > 7 ? len - 7 : 0;
  final previousEnd = currentStart;
  final previousStart = len > 14 ? len - 14 : 0;
  return (
    current: _sum(daily.sublist(currentStart)),
    previous: _sum(daily.sublist(previousStart, previousEnd)),
  );
}

List<Tip> tips(Report report, List<Link> links, DateTime now) {
  final result = <Tip>[];

  if (report.daily.length >= 28) {
    final days = List<int>.filled(7, 0);
    final recent = report.daily.sublist(report.daily.length - 28);
    final offset = report.daily.length - 28;
    final startMs = report.start.millisecondsSinceEpoch;
    for (var i = 0; i < recent.length; i++) {
      final date = DateTime.fromMillisecondsSinceEpoch(
        startMs + (offset + i) * _dayMs,
        isUtc: true,
      );
      // JS getUTCDay: Sunday is 0, while Dart weekday is Monday = 1.
      days[date.weekday % 7] += recent[i];
    }
    final total = _sum(recent);
    var max = days[0];
    for (final count in days) {
      if (count > max) max = count;
    }
    final leaders = days.where((count) => count == max).length;
    final active = days.where((count) => count > 0).length;
    if (total >= 20 && active >= 2 && leaders == 1) {
      result.add(WeekdayTip(days.indexOf(max), max / total));
    }
  }

  if (report.total >= 10) {
    final referrer = _top(
      report.breakdown[BreakdownKey.referrers] ?? const [],
      const {''},
    );
    if (referrer != null && referrer.count / report.total >= 0.2) {
      result.add(SourceTip(referrer.name, referrer.count / report.total));
    }
    final device = _top(
      report.breakdown[BreakdownKey.devices] ?? const [],
      const {'', 'Unknown'},
    );
    if (device != null && device.count / report.total >= 0.5) {
      result.add(DeviceTip(device.name, device.count / report.total));
    }
  }

  final quiet = <String>[];
  for (final link in links) {
    final created = link.created;
    if (created == null) continue;
    if (now.difference(created) < _fourteenDays) continue;
    if (link.daily.every((clicks) => clicks == 0)) quiet.add(link.code);
  }
  if (quiet.isNotEmpty) result.add(QuietTip(quiet));

  return result;
}

int _sum(Iterable<int> values) {
  var total = 0;
  for (final value in values) {
    total += value;
  }
  return total;
}

Count? _top(List<Count> rows, Set<String> skip) {
  Count? best;
  for (final row in rows) {
    if (skip.contains(row.name)) continue;
    if (best == null || row.count > best.count) best = row;
  }
  return best;
}
