import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/link.dart';
import '../core/server.dart';
import '../state/links/links_bloc.dart';
import '../state/links/links_event.dart';
import '../state/links/links_state.dart';
import '../state/report/report_bloc.dart';
import '../state/report/report_event.dart';
import '../state/report/report_state.dart';
import 'frame.dart';
import 'kit/button.dart';
import 'kit/copy_button.dart';
import 'kit/empty.dart';
import 'kit/section.dart';
import 'kit/select.dart';
import 'kit/sheet.dart';
import 'kit/skeleton.dart';
import 'links/campaign_sheet.dart';
import 'links/qr_sheet.dart';
import 'links/site_icon.dart';
import 'report/report_view.dart';
import 'theme.dart';

/// One link: what to do with it, and its own analytics.
class LinkPage extends StatelessWidget {
  const LinkPage(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          context.read<LinksBloc>().report(code: code)
            ..add(const ReportEvent.load()),
      child: BlocConsumer<LinksBloc, LinksState>(
        listenWhen: (old, now) =>
            old.links != now.links && now.find(code) != null,
        listener: (context, _) =>
            context.read<ReportBloc>().add(const ReportEvent.load()),
        builder: (context, state) {
          final link = state.find(code);
          return Frame(
            leading: Transform.translate(
              offset: const Offset(-10, 0),
              child: SnipButton(
                'Back',
                icon: LucideIcons.chevronLeft,
                kind: ButtonKind.ghost,
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/links'),
              ),
            ),
            actions: [
              if (link != null && !link.sample)
                SnipIconButton(
                  LucideIcons.ellipsis,
                  label: 'More actions',
                  onPressed: () => _more(context, link),
                ),
            ],
            child: ScrollPage(
              onRefresh: context.read<LinksBloc>().reload,
              children: [
                if (state.links == null)
                  const BoneReport()
                else if (link == null)
                  Empty(
                    icon: LucideIcons.compass,
                    title: 'Nothing at this address',
                    text: 'The link may have been deleted, or its name is spelled differently.',
                    action: SnipButton(
                      'See all links',
                      onPressed: () => context.go('/links'),
                    ),
                  )
                else ...[
                  _Head(link),
                  if (link.clicks == 0)
                    const Empty(
                      icon: LucideIcons.mousePointerClick,
                      title: 'No clicks yet',
                      text: 'Copy this link and share it. Clicks show up here with their source, country and device.',
                    )
                  else
                    BlocBuilder<ReportBloc, ReportState>(
                      builder: (context, report) => ReportView(
                        state: report,
                        links: state.links!,
                        link: link,
                        onOpenLink: (_) {},
                        onSeeLinks: () => context.go('/links'),
                        onSeeActivity: () =>
                            context.go('/activity?link=${link.code}'),
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _more(BuildContext context, Link link) async {
    final action = await showSnipSheet<_Action>(
      context,
      title: '/${link.code}',
      builder: (context) => Column(
        children: [
          for (final (action, icon, label) in [
            (_Action.open, LucideIcons.externalLink, 'Open short link'),
            (_Action.tag, LucideIcons.tag, 'Tag campaign'),
            // A blocked link stays, or its name could be used again.
            if (!link.blocked)
              (_Action.delete, LucideIcons.trash2, 'Delete link'),
          ])
            SheetRow(
              icon: icon,
              label: label,
              danger: action == _Action.delete,
              onTap: () => Navigator.pop(context, action),
            ),
        ],
      ),
    );
    if (!context.mounted) return;
    switch (action) {
      case null:
        break;
      case _Action.open:
        await launchUrl(
          shortUrl(link.code),
          mode: LaunchMode.externalApplication,
        );
      case _Action.tag:
        await showCampaign(context, link.code);
      case _Action.delete:
        final router = GoRouter.of(context);
        context.read<LinksBloc>().add(const LinksEvent.cleared());
        final deleted = await showSnipSheet<bool>(
          context,
          title: 'Delete this link?',
          builder: (_) => _Delete(link.code),
        );
        if (deleted ?? false) {
          router.canPop() ? router.pop() : router.go('/links');
        }
    }
  }
}

enum _Action { open, tag, delete }

class _Head extends StatelessWidget {
  const _Head(this.link);

  final Link link;

  Future<void> _share(BuildContext context) async {
    final box = context.findRenderObject()! as RenderBox;
    await SharePlus.instance.share(
      ShareParams(
        uri: shortUrl(link.code),
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(gutter, 20, gutter, 20),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.tone.line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SiteIcon(link.url, sample: link.sample, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      '/${link.code}',
                      style: context.styles.title.copyWith(fontSize: 22),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: link.sample
                        ? null
                        : () => launchUrl(
                            Uri.parse(link.url),
                            mode: LaunchMode.externalApplication,
                          ),
                    child: Text(
                      shortAddress(link.url),
                      style: context.styles.bodyMuted.copyWith(
                        decoration: link.sample
                            ? null
                            : TextDecoration.underline,
                        decorationColor: context.tone.line2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (link.blocked) const BlockedBadge(),
        if (link.sample)
          const SampleBadge()
        else ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CopyButton(
                  '${shortUrl(link.code)}',
                  label: 'Copy link',
                  kind: ButtonKind.primary,
                ),
              ),
              const SizedBox(width: 8),
              Builder(
                builder: (context) => SnipIconButton(
                  LucideIcons.share,
                  label: 'Share',
                  bordered: true,
                  onPressed: () => _share(context),
                ),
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
      ],
    ),
  );
}

/// Closes with true once the link is gone.
class _Delete extends StatelessWidget {
  const _Delete(this.code);

  final String code;

  @override
  Widget build(BuildContext context) => BlocConsumer<LinksBloc, LinksState>(
    listenWhen: (old, now) => old.find(code) != null && now.find(code) == null,
    listener: (context, _) => Navigator.pop(context, true),
    builder: (context, state) => ConfirmBody(
      action: 'Delete link',
      busy: state.deleting != null,
      error: state.deleteError,
      onConfirm: () => context.read<LinksBloc>().add(LinksEvent.delete(code)),
      text: TextSpan(
        children: [
          TextSpan(text: '/$code', style: context.styles.strong),
          const TextSpan(
            text: ' will stop working everywhere it’s shared, and its click history will be deleted.',
          ),
        ],
      ),
    ),
  );
}
