import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/link.dart';
import '../core/server.dart';
import '../state/links/links_bloc.dart';
import '../state/links/links_state.dart';
import 'auth_page.dart';
import 'frame.dart';
import 'kit/button.dart';
import 'kit/copy_button.dart';
import 'kit/section.dart';
import 'links/qr_sheet.dart';
import 'links/shortener.dart';
import 'report/example_report.dart';
import 'theme.dart';
import 'web_links.dart';

/// Before signing in: make a link right away, and see what an account adds.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.expired});

  final bool expired;

  @override
  Widget build(BuildContext context) => Frame(
    leading: const Wordmark(),
    actions: [
      SnipButton(
        'Log in',
        kind: ButtonKind.ghost,
        onPressed: () => openAuth(context, login: true),
      ),
      const SizedBox(width: 4),
      SnipButton('Sign up', onPressed: () => openAuth(context, login: false)),
      const SizedBox(width: gutter - 10),
    ],
    child: ScrollPage(
      children: [
        if (expired)
          Container(
            color: context.tone.fill,
            padding: const EdgeInsets.symmetric(
              horizontal: gutter,
              vertical: 12,
            ),
            child: Text(
              'You were signed out. Log in again to see your links.',
              style: context.styles.label,
            ),
          ),
        Container(
          padding: const EdgeInsets.fromLTRB(gutter, 34, gutter, 28),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.tone.line)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Short links that are easy to share',
                  style: context.styles.hero,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Paste a long web address and get a short one. It’s free, and you don’t need an account.',
                style: context.styles.bodyMuted.copyWith(
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const Section(
          child: Padding(
            padding: EdgeInsets.fromLTRB(gutter, 22, gutter, 26),
            child: Shortener(),
          ),
        ),
        BlocBuilder<LinksBloc, LinksState>(
          builder: (context, state) => state.links!.isEmpty
              ? const SizedBox()
              : _GuestLinks(state.links!),
        ),
        const _Facts(),
        const ExampleReport(
          title: 'See what happens after you share',
          text: 'Every link you save to a free account gets its own report. Slide along the chart to read any day.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(gutter, 32, gutter, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Keep your links and see their clicks',
                style: context.styles.title,
              ),
              const SizedBox(height: 6),
              Text(
                'A free account takes about a minute.',
                style: context.styles.bodyMuted,
              ),
              const SizedBox(height: 20),
              SnipButton(
                'Create a free account',
                kind: ButtonKind.primary,
                large: true,
                onPressed: () => openAuth(context, login: false),
              ),
              const SizedBox(height: 14),
              const WebLinks(),
            ],
          ),
        ),
      ],
    ),
  );
}

class _GuestLinks extends StatelessWidget {
  const _GuestLinks(this.links);

  final List<Link> links;

  @override
  Widget build(BuildContext context) => Section(
    title: 'Your short links',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 8),
          child: Text(
            'This list clears when you close the app, so copy your links first.',
            style: context.styles.small,
          ),
        ),
        for (final link in links)
          Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(shortLabel(link.code), style: context.styles.strong),
                      Text(
                        link.url,
                        style: context.styles.small,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                CopyButton('${shortUrl(link.code)}', compact: true),
                SnipIconButton(
                  LucideIcons.qrCode,
                  label: 'Show QR code',
                  onPressed: () => showQr(context, link.code),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
      ],
    ),
  );
}

class _Facts extends StatelessWidget {
  const _Facts();

  static const _facts = [
    (
      LucideIcons.link2,
      'Shorten any web address',
      'Your short link works right away.',
    ),
    (
      LucideIcons.penLine,
      'Custom alias',
      'Pick a name people can read, or get a short code.',
    ),
    (
      LucideIcons.qrCode,
      'QR codes',
      'Show or save one for every link you make.',
    ),
    (
      LucideIcons.infinity,
      'Links that don’t expire',
      'They keep working after you close the app.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (icon, title, text) in _facts)
        Section(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: gutter,
              vertical: 16,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(icon, size: 19),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.styles.heading),
                      Text(text, style: context.styles.bodyMuted),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
