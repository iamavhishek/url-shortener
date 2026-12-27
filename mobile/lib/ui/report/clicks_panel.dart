import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/report.dart';
import '../../core/csv.dart';
import '../../core/format.dart';
import '../../state/report/report_bloc.dart';
import '../../state/report/report_event.dart';
import '../../state/report/report_state.dart';
import '../kit/button.dart';
import '../kit/empty.dart';
import '../kit/select.dart';
import '../kit/switch.dart';
import '../theme.dart';
import 'chart.dart';

const _ranges = <Option<Days>>[
  (value: Days.week, label: 'Last 7 days'),
  (value: Days.month, label: 'Last 30 days'),
  (value: Days.quarter, label: 'Last 90 days'),
  (value: Days.all, label: 'All time'),
];

/// How many clicks, and how they moved.
class ClicksPanel extends StatelessWidget {
  const ClicksPanel({
    super.key,
    required this.state,
    required this.lifetime,
    this.tools = true,
  });

  final ReportState state;

  /// Every click ever counted, including those before this report.
  final int lifetime;

  /// The range, the bot switch and the export.
  final bool tools;

  Report get _report => state.report!;
  int get _last => _report.daily.length - 1;

  /// Names the year too once the chart spans more than one.
  String _when(int i) {
    final date = dateAt(_report.start, i);
    return day(date) + (_last >= 365 ? ', ${date.year}' : '');
  }

  String _tick(int i) {
    if (i == _last) return 'Today';
    return _last > 6
        ? _when(i)
        : DateFormat('EEE', 'en_US').format(dateAt(_report.start, i));
  }

  Future<void> _export(BuildContext context) async {
    final sample = context.read<ReportBloc>().sample;
    final box = context.findRenderObject() as RenderBox?;
    final date = _report.start.toIso8601String().substring(0, 10);
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(utf8.encode(reportCsv(_report)), mimeType: 'text/csv'),
        ],
        fileNameOverrides: ['snip-${sample ? 'sample-' : ''}$date.csv'],
        // An iPad points its share panel at the button.
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReportBloc>();
    final Report(:daily, :total, :previous) = _report;
    final all = state.covered == Days.all;
    final peak = daily.reduce(math.max);
    final average = total / daily.length;
    final change = previous == 0 ? 0 : ((total / previous - 1) * 100).round();
    final first = math.max(0, daily.indexWhere((n) => n > 0));
    final before = all
        ? (total > 0 ? 'Since ${_when(first)}' : '')
        : previous > 0
        ? '${number(previous)} in the ${daily.length} days before'
        : 'None in the ${daily.length} days before';
    final active = daily.where((n) => n > 0).length;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.tone.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 18, gutter, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Clicks ${all ? 'of all time' : period(state.covered)}',
                  style: context.styles.bodyMuted,
                ),
                Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(number(total), style: context.styles.figure),
                    if (change != 0) _Delta(change),
                    if (before.isNotEmpty)
                      Text(before, style: context.styles.small),
                  ],
                ),
                if (tools) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SnipSelect(
                            label: 'Date range',
                            value: state.days,
                            options: _ranges,
                            onChanged: (days) =>
                                bloc.add(ReportEvent.load(days: days)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SnipSwitch(
                        label: 'Hide bots',
                        value: state.excludeBots,
                        onChanged: (exclude) =>
                            bloc.add(ReportEvent.load(excludeBots: exclude)),
                      ),
                      const SizedBox(width: 12),
                      Builder(
                        builder: (context) => SnipIconButton(
                          LucideIcons.download,
                          label: 'Export CSV',
                          bordered: true,
                          onPressed: () => _export(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (total == 0)
            Empty(
              icon: LucideIcons.mousePointerClick,
              title: all
                  ? 'No clicks to show'
                  : 'No clicks ${period(state.covered)}',
              text: state.excludeBots
                  ? 'Likely bots are hidden. Turn off Hide bots to count every click.'
                  : all
                  ? 'The clicks on record came before Snip kept details for each one.'
                  : 'Earlier clicks: ${number(lifetime)}. Share a link again to get things moving.',
              action: all
                  ? null
                  : SnipButton(
                      'Show all time',
                      onPressed: () =>
                          bloc.add(const ReportEvent.load(days: Days.all)),
                    ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(gutter, 26, gutter, 0),
              child: ClicksChart(
                daily: daily,
                labelFor: _when,
                summary:
                    'Clicks per day from ${_when(0)} to today. Best day ${_when(daily.indexOf(peak))} with $peak.',
              ),
            ),
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(gutter, 10, gutter, 16),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.5,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final i
                          in _last == 6
                              ? [0, 1, 2, 3, 4, 5, 6]
                              // Four dates fit a phone at larger text sizes too.
                              : [
                                  for (var i = 0; i < 4; i++)
                                    (i * _last / 3).round(),
                                ])
                        Text(_tick(i), style: context.styles.tiny),
                    ],
                  ),
                ),
              ),
            ),
            _Stats([
              (
                name: 'Today',
                value: number(daily.last),
                detail: daily.length > 1
                    ? '${number(daily[_last - 1])} yesterday'
                    : '',
                dashed: false,
              ),
              (
                name: 'Best day',
                value: number(peak),
                detail: _when(daily.indexOf(peak)),
                dashed: false,
              ),
              (
                name: 'Daily average',
                value: average < 10
                    ? NumberFormat('#,##0.#', 'en_US').format(average)
                    : number(average.round()),
                detail: '',
                dashed: true,
              ),
              if (all)
                (
                  name: 'Days with clicks',
                  value: number(active),
                  detail: 'of ${number(daily.length - first)}',
                  dashed: false,
                )
              else
                (
                  name: 'All time',
                  value: number(lifetime),
                  detail: '',
                  dashed: false,
                ),
            ]),
          ],
        ],
      ),
    );
  }
}

class _Delta extends StatelessWidget {
  const _Delta(this.change);

  final int change;

  @override
  Widget build(BuildContext context) {
    final up = change > 0;
    final color = up ? context.tone.positive : context.tone.negative;
    return Semantics(
      label: '${change.abs()}% ${up ? 'up' : 'down'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(5, 3, 8, 3),
        decoration: BoxDecoration(
          color: up ? context.tone.positiveTint : context.tone.negativeTint,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              up ? LucideIcons.arrowUpRight : LucideIcons.arrowDownRight,
              size: 14,
              color: color,
            ),
            const SizedBox(width: 2),
            Text(
              '${number(change.abs())}%',
              style: context.styles.tiny.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef _Stat = ({String name, String value, String detail, bool dashed});

class _Stats extends StatelessWidget {
  const _Stats(this.stats);

  final List<_Stat> stats;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < stats.length; i += 2)
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.tone.line)),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _cell(context, stats[i])),
                VerticalDivider(width: 1, color: context.tone.line),
                Expanded(child: _cell(context, stats[i + 1])),
              ],
            ),
          ),
        ),
    ],
  );

  Widget _cell(BuildContext context, _Stat stat) => Padding(
    padding: const EdgeInsets.fromLTRB(gutter, 12, 12, 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // The same dashes as the average line in the chart.
            if (stat.dashed)
              Padding(
                padding: const EdgeInsets.only(right: 7),
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Container(
                        width: 4,
                        height: 1.5,
                        margin: const EdgeInsets.only(right: 2),
                        color: const Color(0xFF878B95),
                      ),
                  ],
                ),
              ),
            Flexible(child: Text(stat.name, style: context.styles.small)),
          ],
        ),
        Wrap(
          spacing: 7,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(stat.value, style: context.styles.stat),
            if (stat.detail.isNotEmpty)
              Text(stat.detail, style: context.styles.small),
          ],
        ),
      ],
    ),
  );
}
