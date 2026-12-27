import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/link.dart';
import '../models/visit_record.dart';
import '../core/server.dart';
import '../core/format.dart';
import '../state/links/links_bloc.dart';
import '../state/links/links_event.dart';
import '../state/links/links_state.dart';
import '../state/report/report_bloc.dart';
import '../state/report/report_event.dart';
import '../state/report/report_state.dart';
import '../state/tips.dart';
import 'frame.dart';
import 'kit/button.dart';
import 'kit/copy_button.dart';
import 'kit/empty.dart';
import 'kit/notice.dart';
import 'kit/section.dart';
import 'kit/skeleton.dart';
import 'links/qr_sheet.dart';
import 'report/report_view.dart';
import 'theme.dart';

(String, String) _headline(List<Link> links, int lifetime, News? news) {
  if (links.isEmpty) {
    return ('Let’s get your first click', 'Three steps, about a minute.');
  }
  if (lifetime == 0) {
    return (
      links.length == 1
          ? 'Your link is ready to share'
          : 'Your links are ready to share',
      'Clicks show up here as soon as someone opens one.',
    );
  }
  if (news == null) {
    final recent = links.fold(0, (sum, link) => sum + week(link.daily).current);
    return (
      '${recent == 0 ? 'No' : number(recent)} ${recent == 1 ? 'click' : 'clicks'} in the last 7 days',
      '${number(links.length)} ${links.length == 1 ? 'link' : 'links'}, ${number(lifetime)} ${lifetime == 1 ? 'click' : 'clicks'} in total',
    );
  }
  final seen = 'You were last here ${ago(news.since, DateTime.now().toUtc())}.';
  if (news.clicks == 0) {
    return (
      'No new clicks since your last visit',
      '$seen Share a link again to get things moving.',
    );
  }
  final top = news.top;
  return (
    '${number(news.clicks)} new ${news.clicks == 1 ? 'click' : 'clicks'} since your last visit',
    top != null && links.length > 1
        ? '$seen /s/${top.code} got the most, with ${number(top.clicks)}.'
        : seen,
  );
}

/// The button that opens the form on the Links page.
class NewLinkButton extends StatelessWidget {
  const NewLinkButton({super.key});

  @override
  Widget build(BuildContext context) => SnipIconButton(
    LucideIcons.plus,
    label: 'New link',
    primary: true,
    onPressed: () => context.go('/links?new=1'),
  );
}

class ExitDemo extends StatelessWidget {
  const ExitDemo({super.key});

  @override
  Widget build(BuildContext context) => SnipButton(
    'Exit demo',
    onPressed: () =>
        context.read<LinksBloc>().add(const LinksEvent.demo(false)),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final demo = context.select((LinksBloc bloc) => bloc.state.demo);
    return BlocProvider(
      key: ValueKey(demo),
      create: (context) => context.read<LinksBloc>().report(),
      child: const _Home(),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  @override
  void initState() {
    super.initState();
    if (context.read<LinksBloc>().state.lifetime > 0) {
      context.read<ReportBloc>().add(const ReportEvent.load());
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<LinksBloc, LinksState>(
    // New counts need a new report.
    listenWhen: (old, now) => old.links != now.links && now.lifetime > 0,
    listener: (context, _) =>
        context.read<ReportBloc>().add(const ReportEvent.load()),
    builder: (context, state) {
      final links = state.links;
      if (links == null) {
        return ScrollPage(
          onRefresh: context.read<LinksBloc>().reload,
          children: [
            if (state.error != null)
              ErrorText(state.error!, padding: const EdgeInsets.all(gutter))
            else
              const BoneReport(),
          ],
        );
      }
      final (title, text) = _headline(
        links,
        state.lifetime,
        state.demo ? null : state.news,
      );
      return ScrollPage(
        onRefresh: context.read<LinksBloc>().reload,
        children: [
          PageHead(
            title: title,
            text: text,
            sample: state.demo,
            // A new account gets one clear button, in the first step.
            action: state.demo
                ? const ExitDemo()
                : links.isEmpty
                ? null
                : const NewLinkButton(),
          ),
          if (state.error != null)
            ErrorText(
              state.error!,
              padding: const EdgeInsets.fromLTRB(gutter, 14, gutter, 0),
            ),
          if (state.lifetime == 0)
            _Steps(links.firstOrNull)
          else
            BlocBuilder<ReportBloc, ReportState>(
              builder: (context, report) => ReportView(
                state: report,
                links: links,
                onOpenLink: (code) => context.push('/link/$code'),
                onSeeLinks: () => context.go('/links'),
                onSeeActivity: () => context.go('/activity'),
              ),
            ),
        ],
      );
    },
  );
}

/// What a new account does first.
class _Steps extends StatelessWidget {
  const _Steps(this.latest);

  final Link? latest;

  @override
  Widget build(BuildContext context) {
    final link = latest;
    return Column(
      children: [
        _Step(
          number: 1,
          done: link != null,
          current: link == null,
          title: 'Create a short link',
          text: link != null ? 'Done. It’s saved to your account.' : 'Paste a long web address and get a short one. It’s saved to your account.',
          child: link != null
              ? null
              : SnipButton(
                  'Create a link',
                  kind: ButtonKind.primary,
                  onPressed: () => context.go('/links?new=1'),
                ),
        ),
        _Step(
          number: 2,
          current: link != null,
          title: 'Share it',
          text: 'Send it in a message, post it, or print its QR code.',
          child: link == null
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shortLabel(link.code), style: context.styles.heading),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CopyButton(
                          '${shortUrl(link.code)}',
                          kind: ButtonKind.primary,
                        ),
                        const SizedBox(width: 8),
                        SnipIconButton(
                          LucideIcons.qrCode,
                          label: 'Show QR code',
                          bordered: true,
                          onPressed: () => showQr(context, link.code),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
        const _Step(
          number: 3,
          title: 'See who clicks',
          text: 'Every click tells you when, from where and on what device.',
        ),
        Empty(
          icon: LucideIcons.mousePointerClick,
          title: 'Your clicks will show up here',
          text: 'Curious what that looks like? Take a look around with example clicks.',
          action: SnipButton(
            'Explore sample data',
            onPressed: () =>
                context.read<LinksBloc>().add(const LinksEvent.demo(true)),
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.text,
    this.done = false,
    this.current = false,
    this.child,
  });

  final int number;
  final String title;
  final String text;
  final bool done;
  final bool current;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(gutter),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.tone.line)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done
                ? context.tone.positiveTint
                : current
                ? context.tone.text
                : context.tone.surface,
            border: done || current
                ? null
                : Border.all(color: context.tone.line2),
          ),
          child: done
              ? Icon(LucideIcons.check, size: 15, color: context.tone.positive)
              : Text(
                  '$number',
                  style: context.styles.label.copyWith(
                    color: current ? context.tone.surface : context.tone.text2,
                  ),
                  textScaler: TextScaler.noScaling,
                ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 3),
              Text(title, style: context.styles.heading),
              const SizedBox(height: 2),
              Text(text, style: context.styles.bodyMuted),
              if (child != null) ...[const SizedBox(height: 14), child!],
            ],
          ),
        ),
      ],
    ),
  );
}
