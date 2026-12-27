import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/api_key.dart';
import '../core/server.dart';
import '../core/format.dart';
import '../state/keys/keys_bloc.dart';
import '../state/keys/keys_event.dart';
import '../state/keys/keys_state.dart';
import '../state/session/session_bloc.dart';
import 'frame.dart';
import 'kit/button.dart';
import 'kit/choices.dart';
import 'kit/copy_button.dart';
import 'kit/empty.dart';
import 'kit/field.dart';
import 'kit/notice.dart';
import 'kit/section.dart';
import 'kit/sheet.dart';
import 'kit/skeleton.dart';
import 'keys/connect.dart';
import 'keys/facts.dart';
import 'keys/turned_off.dart';
import 'theme.dart';

const _accesses = <Choice<Access>>[
  (
    value: Access.readCreate,
    label: 'Read and create',
    text: 'Make links and read their clicks, but delete nothing.',
  ),
  (
    value: Access.read,
    label: 'Read only',
    text: 'See links and reports, without changing anything.',
  ),
  (
    value: Access.create,
    label: 'Create only',
    text: 'Make new links, without seeing the ones you have.',
  ),
  (
    value: Access.full,
    label: 'Full access',
    text: 'Everything above, and delete links with their clicks.',
  ),
];

/// The keys of the API or of MCP, and how to use them.
class KeysPage extends StatefulWidget {
  const KeysPage(this.kind, {super.key});

  final KeyKind kind;

  @override
  State<KeysPage> createState() => _KeysPageState();
}

class _KeysPageState extends State<KeysPage> {
  @override
  void initState() {
    super.initState();
    context.read<KeysBloc>().add(const KeysEvent.load());
  }

  Future<void> _create() async {
    final bloc = context.read<KeysBloc>()..add(const KeysEvent.cleared());
    await showSnipSheet<void>(
      context,
      title: 'Create key',
      builder: (_) => _NewKey(widget.kind),
    );
    final secret = bloc.state.secret;
    if (secret == null || !mounted) return;
    await showSnipSheet<void>(
      context,
      title: 'Copy your key',
      builder: (_) => _Secret(secret),
    );
    if (!bloc.isClosed) bloc.add(const KeysEvent.cleared());
  }

  void _delete(ApiKey key) {
    context.read<KeysBloc>().add(const KeysEvent.cleared());
    showSnipSheet<void>(
      context,
      title: 'Delete this key?',
      builder: (_) => _Delete(key),
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<KeysBloc, KeysState>(
    builder: (context, state) {
      final mcp = widget.kind == KeyKind.mcp;
      final on =
          context.watch<SessionBloc>().state.account?.has(widget.kind) ?? true;
      final keys = state.keys?.where((key) => key.kind == widget.kind).toList();
      return ScrollPage(
        onRefresh: context.read<KeysBloc>().reload,
        children: [
          PageHead(
            title: widget.kind.label,
            text: mcp
                ? 'Let an AI assistant make links and read your clicks.'
                : 'Create links and read clicks from your own code.',
            action: !on || keys == null || keys.isEmpty
                ? null
                : SnipIconButton(
                    LucideIcons.plus,
                    label: 'Create key',
                    primary: true,
                    onPressed: _create,
                  ),
          ),
          if (!on)
            TurnedOff(widget.kind)
          else ...[
            Section(
              title: '${widget.kind.label} keys',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.error != null)
                    ErrorText(
                      state.error!,
                      padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 16),
                    ),
                  if (keys == null)
                    if (state.error == null)
                      const Shimmer(child: BoneRows(count: 2, lines: false))
                    else
                      const SizedBox()
                  else if (keys.isEmpty)
                    Empty(
                      icon: mcp ? LucideIcons.plug : LucideIcons.codeXml,
                      title: mcp
                          ? 'Use Snip from your AI assistant'
                          : 'Use Snip from your own code',
                      text: mcp
                          ? 'Create a key, then connect an assistant such as Claude, Codex or Cursor.'
                          : 'Create a key, then make short links and read their clicks from a script, a website or another app.',
                      outline: false,
                      action: SnipButton(
                        'Create key',
                        kind: ButtonKind.primary,
                        onPressed: _create,
                      ),
                    )
                  else
                    for (final key in keys) _row(key),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            if (mcp) const Connect() else const _Start(),
          ],
        ],
      );
    },
  );

  Widget _row(ApiKey key) {
    final used = key.lastUsed;
    return Padding(
      padding: const EdgeInsets.fromLTRB(gutter, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(key.name, style: context.styles.strong),
                Text(
                  '${key.prefix}…',
                  style: context.styles.code.copyWith(
                    color: context.tone.text2,
                  ),
                ),
                Text(
                  _accesses
                      .firstWhere((item) => item.value == key.access)
                      .label,
                  style: context.styles.small,
                ),
                Text(
                  'Created ${day(key.created)} · ${used == null ? 'Never used' : 'Used ${ago(used, DateTime.now().toUtc())}'}',
                  style: context.styles.small,
                ),
              ],
            ),
          ),
          SnipIconButton(
            LucideIcons.trash2,
            label: 'Delete key ${key.name}',
            onPressed: () => _delete(key),
          ),
        ],
      ),
    );
  }
}

class _Delete extends StatelessWidget {
  const _Delete(this.item);

  final ApiKey item;

  @override
  Widget build(BuildContext context) => BlocConsumer<KeysBloc, KeysState>(
    listenWhen: (old, now) => !(now.keys ?? []).any((key) => key.id == item.id),
    listener: (context, _) => Navigator.pop(context),
    builder: (context, state) => ConfirmBody(
      action: 'Delete key',
      busy: state.busy,
      error: state.changeError,
      onConfirm: () => context.read<KeysBloc>().add(KeysEvent.delete(item.id)),
      text: TextSpan(
        children: [
          const TextSpan(text: 'Anything using '),
          TextSpan(text: item.name, style: context.styles.strong),
          const TextSpan(
            text: ' will stop working right away. Links it created stay.',
          ),
        ],
      ),
    ),
  );
}

/// Closes once the key is made.
class _NewKey extends StatefulWidget {
  const _NewKey(this.kind);

  final KeyKind kind;

  @override
  State<_NewKey> createState() => _NewKeyState();
}

class _NewKeyState extends State<_NewKey> {
  final _name = TextEditingController();
  Access _access = Access.readCreate;
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    setState(() => _problem = name.isEmpty ? 'Give the key a name.' : null);
    if (name.isEmpty) return;
    context.read<KeysBloc>().add(KeysEvent.create(widget.kind, name, _access));
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<KeysBloc, KeysState>(
    listenWhen: (old, now) => old.secret == null && now.secret != null,
    listener: (context, _) => Navigator.pop(context),
    builder: (context, state) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        SnipField(
          label: 'Name',
          hint: 'Name it after where you’ll use it.',
          placeholder: widget.kind == KeyKind.api
              ? 'Newsletter script'
              : 'Claude Code',
          controller: _name,
          maxLength: 60,
          action: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 18),
        Choices(
          label: 'Access',
          value: _access,
          options: _accesses,
          onChanged: (access) => setState(() => _access = access),
        ),
        if (_problem ?? state.changeError case final error?) ErrorText(error),
        const SizedBox(height: 20),
        SnipButton(
          state.busy ? 'Creating…' : 'Create key',
          kind: ButtonKind.primary,
          large: true,
          onPressed: state.busy ? null : _submit,
        ),
      ],
    ),
  );
}

class _Secret extends StatelessWidget {
  const _Secret(this.secret);

  final String secret;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Copy this key now and keep it somewhere safe. You won’t be able to see it again.',
        style: context.styles.bodyMuted,
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: context.tone.hover,
          borderRadius: BorderRadius.circular(controlRadius),
          border: Border.all(color: context.tone.line),
        ),
        child: SelectableText(secret, style: context.styles.code),
      ),
      const SizedBox(height: 20),
      CopyButton(
        secret,
        label: 'Copy key',
        kind: ButtonKind.primary,
        large: true,
      ),
      const SizedBox(height: 8),
      SnipButton('Done', large: true, onPressed: () => Navigator.pop(context)),
    ],
  );
}

/// The basics. Code examples are easier to use on a computer.
class _Start extends StatelessWidget {
  const _Start();

  @override
  Widget build(BuildContext context) {
    return Section(
      title: 'Getting started',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Facts([
              (name: 'Base URL', text: '$server/api/v1', code: true),
              (
                name: 'Authentication',
                text: 'Authorization: Bearer snip_…',
                code: true,
              ),
              (
                name: 'Limits',
                text: '120 requests a minute and 100 new links an hour for your account, shared with MCP.',
                code: false,
              ),
              (
                name: 'Security',
                text: 'Keep keys on your server, and give each one only the access it needs.',
                code: false,
              ),
            ]),
            SnipButton(
              'See examples on the web',
              trailing: LucideIcons.externalLink,
              onPressed: () => launchUrl(
                server.replace(path: '/dashboard/api'),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
