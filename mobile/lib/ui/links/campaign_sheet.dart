import 'package:material_ui/material_ui.dart';

import '../../core/server.dart';
import '../kit/button.dart';
import '../kit/copy_button.dart';
import '../kit/field.dart';
import '../kit/sheet.dart';
import '../theme.dart';

Future<void> showCampaign(BuildContext context, String code) => showSnipSheet(
  context,
  title: 'Tag campaign',
  builder: (_) => _Campaign(code),
);

class _Campaign extends StatefulWidget {
  const _Campaign(this.code);

  final String code;

  @override
  State<_Campaign> createState() => _CampaignState();
}

class _CampaignState extends State<_Campaign> {
  String _source = '';
  String _campaign = '';

  @override
  Widget build(BuildContext context) {
    final tags = {
      if (_source.trim().isNotEmpty) 'utm_source': _source.trim(),
      if (_campaign.trim().isNotEmpty) 'utm_campaign': _campaign.trim(),
    };
    final base = shortUrl(widget.code);
    final url = '${tags.isEmpty ? base : base.replace(queryParameters: tags)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Give each channel a different tag to see what brought people to this link. Anyone with the URL can see these tags.',
          style: context.styles.bodyMuted,
        ),
        const SizedBox(height: 18),
        SnipField(
          label: 'Source',
          placeholder: 'newsletter',
          literal: true,
          maxLength: 80,
          action: TextInputAction.next,
          onChanged: (value) => setState(() => _source = value),
        ),
        const SizedBox(height: 14),
        SnipField(
          label: 'Campaign',
          placeholder: 'summer-launch',
          literal: true,
          maxLength: 80,
          action: TextInputAction.done,
          onChanged: (value) => setState(() => _campaign = value),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: context.tone.hover,
            borderRadius: BorderRadius.circular(controlRadius),
            border: Border.all(color: context.tone.line),
          ),
          child: Text(url, style: context.styles.code),
        ),
        const SizedBox(height: 16),
        CopyButton(
          url,
          label: 'Copy tagged link',
          kind: ButtonKind.primary,
          large: true,
          enabled: tags.isNotEmpty,
        ),
      ],
    );
  }
}
