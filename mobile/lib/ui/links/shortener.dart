import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/link.dart';
import '../../core/server.dart';
import '../../core/address.dart';
import '../../state/links/links_bloc.dart';
import '../../state/links/links_event.dart';
import '../../state/links/links_state.dart';
import '../kit/button.dart';
import '../kit/copy_button.dart';
import '../kit/field.dart';
import '../kit/notice.dart';
import '../theme.dart';
import 'qr_sheet.dart';

/// The form that makes a short link, and the new link right below it.
class Shortener extends StatefulWidget {
  const Shortener({super.key, this.autofocus = false});

  final bool autofocus;

  @override
  State<Shortener> createState() => _ShortenerState();
}

class _ShortenerState extends State<Shortener> {
  final _url = TextEditingController();
  final _alias = TextEditingController();

  /// Something to fix before the link can be sent.
  String? _problem;

  @override
  void initState() {
    super.initState();
    context.read<LinksBloc>().add(const LinksEvent.cleared());
  }

  @override
  void dispose() {
    _url.dispose();
    _alias.dispose();
    super.dispose();
  }

  void _submit() {
    final address = webAddress(_url.text);
    final alias = _alias.text.trim();
    setState(() {
      _problem = address == null
          ? 'Enter a web address, such as example.com/page.'
          : alias.isNotEmpty &&
                !RegExp(r'^[A-Za-z0-9_-]{3,40}$').hasMatch(alias)
          ? 'Use 3 to 40 letters, digits, hyphens or underscores for the alias.'
          : null;
    });
    if (_problem != null) return;
    context.read<LinksBloc>().add(LinksEvent.create(address!, alias));
  }

  void _created() {
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
    setState(() {
      _url.clear();
      _alias.clear();
    });
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (!mounted) return;
    setState(() {
      if (text == null || text.trim().isEmpty) {
        _problem = 'There is no text to paste.';
      } else {
        _url.text = text.trim();
        _problem = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<LinksBloc, LinksState>(
    listenWhen: (old, now) => now.created != null && old.created != now.created,
    listener: (_, _) => _created(),
    builder: (context, state) => _form(state),
  );

  Widget _form(LinksState state) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SnipField(
        label: 'Long URL',
        icon: LucideIcons.link2,
        placeholder: 'Paste a long URL',
        controller: _url,
        keyboard: TextInputType.url,
        action: TextInputAction.next,
        literal: true,
        autofocus: widget.autofocus,
        maxLength: 4096,
        onChanged: (_) => setState(() => _problem = null),
        end: _url.text.isEmpty
            ? SnipIconButton(
                LucideIcons.clipboard,
                label: 'Paste',
                onPressed: _paste,
              )
            : SnipIconButton(
                LucideIcons.x,
                label: 'Clear URL',
                onPressed: () => setState(_url.clear),
              ),
      ),
      const SizedBox(height: 14),
      SnipField(
        label: 'Custom alias',
        optional: true,
        prefix: '/s/',
        placeholder: 'your-name',
        controller: _alias,
        action: TextInputAction.done,
        literal: true,
        maxLength: 40,
        onSubmitted: (_) => _submit(),
      ),
      if (_problem ?? state.createError case final error?) ErrorText(error),
      const SizedBox(height: 16),
      SnipButton(
        state.creating ? 'Shortening…' : 'Shorten link',
        trailing: LucideIcons.arrowRight,
        kind: ButtonKind.primary,
        large: true,
        onPressed: state.creating ? null : _submit,
      ),
      if (state.created case final link?) ...[
        const SizedBox(height: 16),
        _Made(
          link,
          onDismiss: () =>
              context.read<LinksBloc>().add(const LinksEvent.cleared()),
        ),
      ],
    ],
  );
}

class _Made extends StatelessWidget {
  const _Made(this.link, {required this.onDismiss});

  final Link link;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
    decoration: BoxDecoration(
      color: context.tone.positiveSoft,
      borderRadius: BorderRadius.circular(controlRadius),
      border: Border.all(color: context.tone.positiveLine),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            LucideIcons.circleCheck,
            size: 19,
            color: context.tone.positive,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  'Your link is ready',
                  style: context.styles.label.copyWith(
                    color: context.tone.positive,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => launchUrl(
                  shortUrl(link.code),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text(
                  shortLabel(link.code),
                  style: context.styles.heading.copyWith(fontSize: 16),
                ),
              ),
              Text(
                link.url,
                style: context.styles.small,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  CopyButton(
                    '${shortUrl(link.code)}',
                    kind: ButtonKind.primary,
                  ),
                  const SizedBox(width: 6),
                  SnipIconButton(
                    LucideIcons.qrCode,
                    label: 'Show QR code',
                    onPressed: () => showQr(context, link.code),
                  ),
                ],
              ),
            ],
          ),
        ),
        SnipIconButton(LucideIcons.x, label: 'Dismiss', onPressed: onDismiss),
      ],
    ),
  );
}
