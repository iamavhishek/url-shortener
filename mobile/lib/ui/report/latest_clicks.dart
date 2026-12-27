import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/report.dart';
import '../../core/format.dart';
import '../flags.dart';
import '../kit/section.dart';
import '../theme.dart';

class LatestClicks extends StatelessWidget {
  const LatestClicks({
    super.key,
    required this.report,
    required this.single,
    required this.onSeeAll,
    required this.onOpen,
  });

  final Report report;

  /// All clicks belong to one link, so its name isn't repeated.
  final bool single;
  final VoidCallback onSeeAll;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) => Section(
    title: 'Latest clicks',
    action: 'See all',
    onAction: onSeeAll,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          for (final visit in report.recent.take(5))
            VisitRow(
              visit: visit,
              showLink: !single,
              onTap: single ? null : () => onOpen(visit.code),
            ),
        ],
      ),
    ),
  );
}

/// One click: which link, from where, on what and when.
class VisitRow extends StatelessWidget {
  const VisitRow({
    super.key,
    required this.visit,
    required this.showLink,
    this.detailed = false,
    this.onTap,
  });

  final Visit visit;
  final bool showLink;

  /// Adds the campaign tags, the browser and the system.
  final bool detailed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bot = visit.ai.isEmpty ? 'Likely bot' : '${visit.ai} bot';
    final source = !detailed && visit.automated && visit.ai.isNotEmpty
        ? bot
        : nameFor(BreakdownKey.referrers, visit.referrer);
    final flag = flagFor(visit.country);
    String join(List<String> parts) =>
        parts.where((part) => part.isNotEmpty).join(' · ');
    final lines = detailed
        ? [
            join([if (showLink) source, visit.source, visit.campaign]),
            join([
              visit.device,
              visit.browser,
              visit.os,
              if (visit.automated) bot,
            ]),
            join([
              visit.city,
              visit.country.isEmpty ? 'Unknown location' : visit.country,
            ]),
          ]
        : [
            join([showLink ? source : visit.device, visit.city, visit.country]),
          ];
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: gutter, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 36,
                  height: 36,
                  margin: const EdgeInsets.only(top: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.tone.fill,
                    shape: BoxShape.circle,
                  ),
                  child: flag == null
                      ? Icon(
                          LucideIcons.globe,
                          size: 17,
                          color: context.tone.text2,
                        )
                      : Text(
                          flag,
                          style: const TextStyle(fontSize: 19),
                          textScaler: TextScaler.noScaling,
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            showLink ? '/s/${visit.code}' : source,
                            style: context.styles.strong,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          ago(visit.time, DateTime.now().toUtc()),
                          style: context.styles.small,
                        ),
                      ],
                    ),
                    for (final line in lines)
                      if (line.isNotEmpty)
                        Text(line, style: context.styles.small),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
