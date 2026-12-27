import 'package:flutter_test/flutter_test.dart';
import 'package:snip/models/report.dart';
import 'package:snip/core/format.dart';

void main() {
  test('number groups digits as en-US', () {
    expect(number(0), '0');
    expect(number(999), '999');
    expect(number(1000), '1,000');
    expect(number(1234567), '1,234,567');
    expect(number(-1234), '-1,234');
  });

  test('dateAt adds whole days to the start', () {
    final start = DateTime.utc(2024, 1, 1);
    expect(dateAt(start, 0), DateTime.utc(2024, 1, 1));
    expect(dateAt(start, 4), DateTime.utc(2024, 1, 5));
    expect(dateAt(start, 35), DateTime.utc(2024, 2, 5));
  });

  test('day formats a short UTC date', () {
    expect(day(DateTime.utc(2024, 12, 4)), 'Dec 4');
    expect(day(DateTime.utc(2024, 1, 1, 23, 30)), 'Jan 1');
    // A local time is formatted in UTC.
    final local = DateTime.utc(2024, 12, 5, 1).toLocal();
    expect(day(local), 'Dec 5');
  });

  test('period completes the phrase "clicks …"', () {
    expect(period(Days.week), 'in the last 7 days');
    expect(period(Days.month), 'in the last 30 days');
    expect(period(Days.quarter), 'in the last 90 days');
    expect(period(Days.all), 'since the first one');
  });

  test('percentage rounds and handles an empty total', () {
    expect(percentage(0, 0), '0%');
    expect(percentage(1, 0), '0%');
    expect(percentage(1, 3), '33%');
    expect(percentage(2, 3), '67%');
    expect(percentage(1, 2), '50%');
    expect(percentage(3, 3), '100%');
  });

  test('titles cover every breakdown key', () {
    expect(titles.keys.toSet(), BreakdownKey.values.toSet());
    expect(titles[BreakdownKey.links], 'Top links');
    expect(titles[BreakdownKey.sources], 'UTM sources');
    expect(titles[BreakdownKey.systems], 'OS');
    expect(titles[BreakdownKey.traffic], 'Traffic');
  });

  test('nameFor labels empty values by breakdown', () {
    expect(nameFor(BreakdownKey.links, 'abc'), '/s/abc');
    expect(nameFor(BreakdownKey.countries, 'India'), 'India');
    expect(nameFor(BreakdownKey.referrers, ''), 'Direct or unknown');
    expect(nameFor(BreakdownKey.campaigns, ''), 'Untagged');
    expect(nameFor(BreakdownKey.sources, ''), 'Untagged');
    expect(nameFor(BreakdownKey.devices, ''), 'Unknown');
    expect(nameFor(BreakdownKey.links, ''), 'Unknown');
  });

  test('ago matches Intl.RelativeTimeFormat with numeric auto', () {
    final now = DateTime.utc(2024, 3, 1, 12);
    String at(Duration elapsed) => ago(now.subtract(elapsed), now);
    expect(at(Duration.zero), 'just now');
    expect(at(const Duration(seconds: 30)), 'just now');
    expect(at(const Duration(minutes: 1)), '1 minute ago');
    expect(at(const Duration(minutes: 3)), '3 minutes ago');
    expect(at(const Duration(minutes: 59)), '59 minutes ago');
    expect(at(const Duration(minutes: 60)), '1 hour ago');
    expect(at(const Duration(hours: 3)), '3 hours ago');
    expect(at(const Duration(hours: 23, minutes: 59)), '23 hours ago');
    expect(at(const Duration(hours: 24)), 'yesterday');
    expect(at(const Duration(days: 2)), '2 days ago');
    expect(at(const Duration(days: 30)), '30 days ago');
  });
}
