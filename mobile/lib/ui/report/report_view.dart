import 'package:material_ui/material_ui.dart';

import '../../models/link.dart';
import '../../models/report.dart';
import '../../core/format.dart';
import '../../state/report/report_state.dart';
import '../../state/tips.dart';
import '../kit/notice.dart';
import '../kit/section.dart';
import '../kit/skeleton.dart';
import '../links/link_tile.dart';
import '../theme.dart';
import 'breakdown.dart';
import 'clicks_panel.dart';
import 'insights.dart';
import 'latest_clicks.dart';

/// Analytics for every link together, or for [link] alone.
class ReportView extends StatelessWidget {
  const ReportView({
    super.key,
    required this.state,
    required this.links,
    this.link,
    required this.onOpenLink,
    required this.onSeeLinks,
    required this.onSeeActivity,
  });

  final ReportState state;
  final List<Link> links;
  final Link? link;
  final ValueChanged<String> onOpenLink;
  final VoidCallback onSeeLinks;
  final VoidCallback onSeeActivity;

  @override
  Widget build(BuildContext context) {
    final report = state.report;
    final error = state.error == null
        ? null
        : ErrorText(
            state.error!,
            padding: const EdgeInsets.fromLTRB(gutter, 16, gutter, 0),
          );
    if (report == null) return error ?? const BoneReport();
    final one = link;
    final bots = (report.breakdown[BreakdownKey.traffic] ?? [])
        .where((item) => item.name == 'Likely bot')
        .fold(0, (sum, item) => sum + item.count);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?error,
        ClicksPanel(
          state: state,
          lifetime:
              one?.clicks ?? links.fold(0, (sum, item) => sum + item.clicks),
        ),
        // One message says it all; the lists would only repeat it.
        if (report.total > 0) ...[
          if (one == null) _topLinks(context, report),
          LatestClicks(
            report: report,
            single: one != null,
            onSeeAll: onSeeActivity,
            onOpen: onOpenLink,
          ),
          Insights(
            tips: tips(
              report,
              one == null ? links : const [],
              DateTime.now().toUtc(),
            ),
            days: state.covered,
            total: report.total,
          ),
          Breakdown(
            report: report,
            options: const [
              BreakdownKey.referrers,
              BreakdownKey.sources,
              BreakdownKey.campaigns,
            ],
          ),
          Breakdown(report: report, options: const [BreakdownKey.countries]),
          Breakdown(
            report: report,
            options: const [
              BreakdownKey.devices,
              BreakdownKey.browsers,
              BreakdownKey.systems,
            ],
          ),
          Breakdown(
            report: report,
            options: const [BreakdownKey.assistants, BreakdownKey.aiBots],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 18, gutter, 32),
            child: Text(
              '${number(bots)} likely bot clicks in this report. Clicks from before tracking began count toward each link’s total, not in this report. Days are in UTC, and each list holds up to 10 results. Device and bot detection are estimates.',
              style: context.styles.tiny,
            ),
          ),
        ],
      ],
    );
  }

  Widget _topLinks(BuildContext context, Report report) {
    final top = [
      for (final Count(:name, :count)
          in report.breakdown[BreakdownKey.links] ?? const <Count>[])
        for (final link in links)
          if (link.code == name) (link: link, count: count),
    ].take(5);
    return Section(
      title: 'Top links',
      action: 'See all ${links.length}',
      onAction: onSeeLinks,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (:link, :count) in top)
            LinkTile(
              link: link,
              count: count,
              detail: percentage(count, report.total),
              divider: false,
              onTap: () => onOpenLink(link.code),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 6, gutter, 16),
            child: Text(
              'Clicks ${period(state.covered)}. The small charts show the last 14 days.',
              style: context.styles.tiny,
            ),
          ),
        ],
      ),
    );
  }
}
