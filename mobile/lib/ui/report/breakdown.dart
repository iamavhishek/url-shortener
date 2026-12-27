import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/report.dart';
import '../../core/format.dart';
import '../flags.dart';
import '../kit/button.dart';
import '../kit/section.dart';
import '../theme.dart';

const _devices = {
  'Mobile': LucideIcons.smartphone,
  'Desktop': LucideIcons.monitor,
  'Tablet': LucideIcons.tablet,
};

/// Said instead of an empty list, where an empty list is normal.
const _nothing = {
  BreakdownKey.assistants: 'No one has come from an AI chat in this period.',
  BreakdownKey.aiBots: 'No visits from AI bots in this period. They are left out while bots are hidden.',
};

const _notes = {
  BreakdownKey.assistants:
      'People who followed your links from an assistant’s answer.',
  BreakdownKey.aiBots:
      'The assistants’ own bots, reading your pages to answer or learn.',
};

/// Clicks split by one property, such as country. More than one option makes
/// tabs.
class Breakdown extends StatefulWidget {
  const Breakdown({super.key, required this.report, required this.options});

  final Report report;
  final List<BreakdownKey> options;

  @override
  State<Breakdown> createState() => _BreakdownState();
}

class _BreakdownState extends State<Breakdown> {
  late BreakdownKey _key = widget.options.first;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.report.breakdown[_key] ?? const [];
    final total = widget.report.total;
    return Section(
      title: widget.options.length == 1 ? titles[_key] : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.options.length > 1)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: context.tone.line)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: gutter),
                child: Row(
                  children: [
                    for (final option in widget.options)
                      _Tab(
                        label: titles[option]!,
                        selected: option == _key,
                        onTap: () => setState(() => _key = option),
                      ),
                  ],
                ),
              ),
            ),
          if (items.isEmpty && _nothing[_key] != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: gutter,
                vertical: 8,
              ),
              child: Text(_nothing[_key]!, style: context.styles.bodyMuted),
            ),
          for (final Count(:name, :count) in _all ? items : items.take(5))
            _Rank(
              name: nameFor(_key, name),
              count: count,
              total: total,
              icon: _key == BreakdownKey.devices ? _devices[name] : null,
              flag: _key == BreakdownKey.countries ? flagFor(name) : null,
            ),
          if (items.length > 5)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: gutter - 10),
                child: SnipButton(
                  _all ? 'Show fewer' : 'Show all ${items.length}',
                  kind: ButtonKind.ghost,
                  onPressed: () => setState(() => _all = !_all),
                ),
              ),
            ),
          if (items.isNotEmpty && _notes[_key] != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: gutter,
                vertical: 10,
              ),
              child: Text(_notes[_key]!, style: context.styles.tiny),
            ),
          if (_key == BreakdownKey.countries) const LocationCredit(),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

/// The licence of the location data asks for this link.
class LocationCredit extends StatelessWidget {
  const LocationCredit({super.key, this.before = 'Approximate · '});

  final String before;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: InkWell(
      onTap: () => launchUrl(
        Uri.parse('https://www.iplocate.io'),
        mode: LaunchMode.externalApplication,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: gutter, vertical: 10),
        child: Text.rich(
          TextSpan(
            text: before,
            children: [
              TextSpan(
                text: 'IP address data by IPLocate.io',
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  decorationColor: context.tone.line2,
                ),
              ),
            ],
          ),
          style: context.styles.tiny,
        ),
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: InkWell(
      onTap: onTap,
      highlightColor: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.only(right: 20),
        constraints: const BoxConstraints(minHeight: 50),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? context.tone.text : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: context.styles.strong.copyWith(
            color: selected ? context.tone.text : context.tone.text2,
          ),
        ),
      ),
    ),
  );
}

class _Rank extends StatelessWidget {
  const _Rank({
    required this.name,
    required this.count,
    required this.total,
    this.icon,
    this.flag,
  });

  final String name;
  final int count;
  final int total;
  final IconData? icon;
  final String? flag;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(gutter - 10, 2, gutter, 2),
      child: Stack(
        children: [
          Positioned.fill(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: total == 0 ? 0 : (count / total).clamp(0, 1),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.tone.fill,
                  borderRadius: const BorderRadius.all(Radius.circular(6)),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 0, 9),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 17, color: context.tone.text2),
                  const SizedBox(width: 9),
                ],
                if (flag != null) ...[
                  ExcludeSemantics(
                    child: Text(flag!, style: const TextStyle(fontSize: 17)),
                  ),
                  const SizedBox(width: 9),
                ],
                Expanded(
                  child: Text(
                    name,
                    style: context.styles.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                Text(number(count), style: context.styles.heading.inColumn),
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(44),
                  child: Text(
                    percentage(count, total),
                    style: context.styles.small.inColumn,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
