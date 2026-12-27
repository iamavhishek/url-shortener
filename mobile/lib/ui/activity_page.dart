import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/report.dart';
import '../state/links/links_bloc.dart';
import '../state/links/links_event.dart';
import '../state/links/links_state.dart';
import '../state/report/report_bloc.dart';
import '../state/report/report_event.dart';
import '../state/report/report_state.dart';
import 'frame.dart';
import 'home_page.dart';
import 'kit/button.dart';
import 'kit/empty.dart';
import 'kit/notice.dart';
import 'kit/section.dart';
import 'kit/select.dart';
import 'kit/skeleton.dart';
import 'kit/switch.dart';
import 'report/breakdown.dart';
import 'report/latest_clicks.dart';
import 'theme.dart';

/// The latest clicks, one by one.
class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key, required this.code});

  /// Only this link, or every link when empty.
  final String code;

  @override
  Widget build(BuildContext context) {
    final demo = context.select((LinksBloc bloc) => bloc.state.demo);
    return BlocProvider(
      key: ValueKey(demo),
      create: (context) =>
          context.read<LinksBloc>().report(code: code, days: Days.quarter),
      child: _Activity(code),
    );
  }
}

class _Activity extends StatefulWidget {
  const _Activity(this.code);

  final String code;

  @override
  State<_Activity> createState() => _ActivityState();
}

class _ActivityState extends State<_Activity> {
  @override
  void initState() {
    super.initState();
    if (context.read<LinksBloc>().state.lifetime > 0) {
      context.read<ReportBloc>().add(const ReportEvent.load());
    }
  }

  @override
  void didUpdateWidget(_Activity old) {
    super.didUpdateWidget(old);
    if (old.code != widget.code) {
      context.read<ReportBloc>().add(ReportEvent.load(code: widget.code));
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<LinksBloc, LinksState>(
    listenWhen: (old, now) => old.links != now.links && now.lifetime > 0,
    listener: (context, state) {
      // The chosen link may have been deleted.
      if (widget.code.isNotEmpty && state.find(widget.code) == null) {
        context.go('/activity');
      } else {
        context.read<ReportBloc>().add(const ReportEvent.load());
      }
    },
    builder: (context, state) => ScrollPage(
      onRefresh: context.read<LinksBloc>().reload,
      children: [
        PageHead(
          title: 'Activity',
          text: 'Your latest clicks, one by one.',
          sample: state.demo,
          action: state.demo ? const ExitDemo() : null,
        ),
        if (state.error != null)
          ErrorText(state.error!, padding: const EdgeInsets.all(gutter)),
        if (state.links == null)
          state.error == null
              ? const Shimmer(child: BoneRows())
              : const SizedBox()
        else if (state.lifetime == 0)
          Empty(
            icon: LucideIcons.activity,
            title: 'Your clicks will be listed here',
            text: state.links!.isEmpty
                ? 'Create a link and share it to see where people come from.'
                : 'Share a link, then come back to see where people came from.',
            action: SnipButton(
              'Explore sample data',
              onPressed: () =>
                  context.read<LinksBloc>().add(const LinksEvent.demo(true)),
            ),
          )
        else
          BlocBuilder<ReportBloc, ReportState>(
            builder: (context, report) => _list(context, state, report),
          ),
      ],
    ),
  );

  Widget _list(BuildContext context, LinksState state, ReportState report) {
    final visits = report.report?.recent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(gutter, 14, gutter, 14),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.tone.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SnipSelect(
                    label: 'Link',
                    value: widget.code,
                    options: [
                      (value: '', label: 'All links'),
                      for (final link in state.links!)
                        (value: link.code, label: '/s/${link.code}'),
                    ],
                    onChanged: (code) => context.go(
                      code.isEmpty ? '/activity' : '/activity?link=$code',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              SnipSwitch(
                label: 'Hide bots',
                value: report.excludeBots,
                onChanged: (exclude) => context.read<ReportBloc>().add(
                  ReportEvent.load(excludeBots: exclude),
                ),
              ),
            ],
          ),
        ),
        if (report.error != null)
          ErrorText(report.error!, padding: const EdgeInsets.all(gutter)),
        if (visits == null)
          report.error == null
              ? const Shimmer(child: BoneRows())
              : const SizedBox()
        else if (visits.isEmpty)
          Empty(
            icon: LucideIcons.activity,
            title: 'No clicks in the last 90 days',
            text: report.excludeBots
                ? 'Likely bots are hidden. Turn off Hide bots to see every click.'
                : 'New clicks are listed here as soon as someone opens a link.',
          )
        else ...[
          for (final visit in visits)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: context.tone.line)),
              ),
              child: VisitRow(
                visit: visit,
                showLink: widget.code.isEmpty,
                detailed: true,
                onTap: widget.code.isEmpty
                    ? () => context.push('/link/${visit.code}')
                    : null,
              ),
            ),
          const SizedBox(height: 8),
          const LocationCredit(
            before: 'The latest 25 clicks from the last 90 days. Locations are approximate · ',
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
