import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/server.dart';
import '../../core/setups.dart';
import '../kit/button.dart';
import '../kit/copy_button.dart';
import '../kit/section.dart';
import '../kit/select.dart';
import '../theme.dart';
import 'facts.dart';

const _examples = [
  'Shorten example.org/spring and call it spring-sale.',
  'Which of my links did best this week, and why?',
  'Tag my spring-sale link for Instagram, email and LinkedIn.',
];

const _tools = [
  ('create_link', 'Make a short link', 'Create'),
  ('list_links', 'Find links and see their clicks', 'Read'),
  ('get_report', 'Read clicks per day and where they came from', 'Read'),
  ('tag_link', 'Tag a link for each place it’s shared', 'Read'),
  ('delete_link', 'Delete a link and its clicks', 'Full'),
];

/// How to connect an AI app, and what it can do then.
class Connect extends StatefulWidget {
  const Connect({super.key});

  @override
  State<Connect> createState() => _ConnectState();
}

class _ConnectState extends State<Connect> {
  int _index = 0;

  Future<void> _share(BuildContext context, String code) async {
    final box = context.findRenderObject()! as RenderBox;
    await SharePlus.instance.share(
      ShareParams(
        text: code,
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final setup = setups[_index];
    final code = setup.code('$server/mcp');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Section(
          title: 'Connect your assistant',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SnipSelect(
                  label: 'App',
                  value: _index,
                  options: [
                    for (final (i, item) in setups.indexed)
                      (value: i, label: item.app),
                  ],
                  onChanged: (index) => setState(() => _index = index),
                  wide: true,
                ),
                const SizedBox(height: 14),
                Text(
                  '${setup.where} Put your own MCP key where it says YOUR_KEY.',
                  style: context.styles.bodyMuted,
                ),
                const SizedBox(height: 12),
                _Code(code),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: CopyButton(code, label: 'Copy setup')),
                    const SizedBox(width: 8),
                    // The app to connect is usually on a computer.
                    Builder(
                      builder: (context) => SnipIconButton(
                        LucideIcons.share,
                        label: 'Send setup to another device',
                        bordered: true,
                        onPressed: () => _share(context, code),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Section(
          title: 'Then just ask',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
            child: Column(
              spacing: 10,
              children: [
                for (final text in _examples)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Icon(
                          LucideIcons.messageSquareText,
                          size: 16,
                          color: context.tone.text2,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(text, style: context.styles.body)),
                    ],
                  ),
              ],
            ),
          ),
        ),
        Section(
          title: 'What it can do',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
            child: Column(
              spacing: 14,
              children: [
                for (final (name, text, access) in _tools)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: context.styles.code),
                            Text(text, style: context.styles.small),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(access, style: context.styles.small),
                    ],
                  ),
              ],
            ),
          ),
        ),
        Section(
          title: 'Good to know',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 8),
            child: Facts([
              (name: 'Server address', text: '$server/mcp', code: true),
              (
                name: 'Other apps',
                text: 'Any app works if it supports MCP over HTTP and lets you set a header. Apps that only connect through a web login, such as Claude on the web, don’t work yet.',
                code: false,
              ),
              (
                name: 'Keys',
                text: 'MCP keys only work here, and API keys only work on the API. Give each assistant its own.',
                code: false,
              ),
              (
                name: 'Limits',
                text: 'As many links as you like, with up to 120 requests a minute for your account, shared with the API.',
                code: false,
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

/// Code keeps its lines and scrolls sideways.
class _Code extends StatelessWidget {
  const _Code(this.code);

  final String code;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.tone.code,
      borderRadius: BorderRadius.circular(controlRadius),
    ),
    clipBehavior: Clip.antiAlias,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(14),
      child: Text(
        code,
        style: context.styles.code.copyWith(color: const Color(0xFFECEEF2)),
      ),
    ),
  );
}
