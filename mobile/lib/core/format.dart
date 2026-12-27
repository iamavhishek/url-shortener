import 'package:intl/intl.dart';

import '../models/report.dart';

final _numbers = NumberFormat.decimalPattern('en_US');
final _dayFormat = DateFormat('MMM d', 'en_US');

String number(int n) => _numbers.format(n);

DateTime dateAt(DateTime start, int i) => start.add(Duration(days: i));

String day(DateTime d) => _dayFormat.format(d.toUtc());

/// Completes "clicks …".
String period(Days days) =>
    days == Days.all ? 'since the first one' : 'in the last ${days.count} days';

String percentage(int n, int total) =>
    total == 0 ? '0%' : '${(n / total * 100).round()}%';

const Map<BreakdownKey, String> titles = {
  BreakdownKey.links: 'Top links',
  BreakdownKey.referrers: 'Referrers',
  BreakdownKey.sources: 'UTM sources',
  BreakdownKey.campaigns: 'Campaigns',
  BreakdownKey.devices: 'Devices',
  BreakdownKey.systems: 'OS',
  BreakdownKey.browsers: 'Browsers',
  BreakdownKey.countries: 'Countries',
  BreakdownKey.regions: 'Regions',
  BreakdownKey.cities: 'Cities',
  BreakdownKey.traffic: 'Traffic',
  BreakdownKey.assistants: 'From AI chats',
  BreakdownKey.aiBots: 'AI bots',
};

String nameFor(BreakdownKey key, String value) {
  if (value.isNotEmpty) {
    return key == BreakdownKey.links ? '/s/$value' : value;
  }
  if (key == BreakdownKey.referrers) return 'Direct or unknown';
  if (key == BreakdownKey.campaigns || key == BreakdownKey.sources) {
    return 'Untagged';
  }
  return 'Unknown';
}

String ago(DateTime then, DateTime now) {
  final minutes =
      ((now.millisecondsSinceEpoch - then.millisecondsSinceEpoch) / 60000)
          .floor();
  if (minutes < 1) return 'just now';
  if (minutes < 60) {
    return minutes == 1 ? '1 minute ago' : '$minutes minutes ago';
  }
  if (minutes < 1440) {
    final hours = (minutes / 60).floor();
    return hours == 1 ? '1 hour ago' : '$hours hours ago';
  }
  final days = (minutes / 1440).floor();
  return days == 1 ? 'yesterday' : '$days days ago';
}
