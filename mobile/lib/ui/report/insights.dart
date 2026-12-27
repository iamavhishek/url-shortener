import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/report.dart';
import '../../core/format.dart';
import '../../state/tips.dart';
import '../kit/section.dart';
import '../theme.dart';

const _weekdays = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];
const _devices = {
  'Mobile': 'Most people click on a phone',
  'Desktop': 'Most people click on a computer',
  'Tablet': 'Most people click on a tablet',
};

/// Sources and devices are compared from this many clicks on.
const _enough = 10;

(IconData, String, String) _wording(Tip tip, String range) {
  String share(double n) => '${(n * 100).round()}%';
  switch (tip) {
    case WeekdayTip():
      return (
        LucideIcons.calendarHeart,
        '${_weekdays[tip.day]} is your best day',
        'It brought ${share(tip.share)} of your clicks in the last four weeks. Try sharing then.',
      );
    case SourceTip():
      return (
        LucideIcons.compass,
        '${tip.name} sends you the most clicks',
        'It brought ${share(tip.share)} of them $range.',
      );
    case DeviceTip():
      return (
        LucideIcons.monitorSmartphone,
        _devices[tip.name] ?? 'Most clicks come from ${tip.name}',
        'That’s ${share(tip.share)} of clicks $range. Check that your pages work well there.',
      );
    case QuietTip(:final codes):
      final one = codes.length == 1;
      final names = [
        for (final code in codes.take(2)) '/s/$code',
        if (codes.length > 2) '${codes.length - 2} more',
      ];
      final list = switch (names) {
        [final a] => a,
        [final a, final b] => '$a and $b',
        _ => '${names[0]}, ${names[1]}, and ${names[2]}',
      };
      return (
        LucideIcons.moonStar,
        one
            ? 'One link has gone quiet'
            : '${codes.length} links have gone quiet',
        'No clicks in two weeks on $list. Share ${one ? 'it' : 'them'} again.',
      );
  }
}

class Insights extends StatelessWidget {
  const Insights({
    super.key,
    required this.tips,
    required this.days,
    required this.total,
  });

  final List<Tip> tips;
  final Days days;

  /// Clicks in the report.
  final int total;

  @override
  Widget build(BuildContext context) => Section(
    title: 'Insights',
    child: Padding(
      padding: const EdgeInsets.fromLTRB(gutter, 2, gutter, 18),
      child: tips.isEmpty
          ? _none(context)
          : Column(
              spacing: 16,
              children: [
                for (final tip in tips)
                  _row(context, _wording(tip, period(days))),
              ],
            ),
    ),
  );

  Widget _row(BuildContext context, (IconData, String, String) wording) {
    final (icon, title, text) = wording;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: context.tone.text2),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.styles.strong),
                Text(text, style: context.styles.small),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _none(BuildContext context) {
    final missing = _enough - total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          missing > 0
              ? '$missing more ${missing == 1 ? 'click' : 'clicks'} to your first insight'
              : 'Nothing stands out yet',
          style: context.styles.strong,
        ),
        if (missing > 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: LinearProgressIndicator(
              value: total / _enough,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              backgroundColor: context.tone.fill,
              semanticsLabel: 'Clicks so far',
            ),
          ),
        Text(
          'You’ll see your best day, your top source and what people click on.',
          style: context.styles.small,
        ),
      ],
    );
  }
}
