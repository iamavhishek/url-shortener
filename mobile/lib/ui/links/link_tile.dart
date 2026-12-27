import 'package:material_ui/material_ui.dart';

import '../../models/link.dart';
import '../../core/server.dart';
import '../../core/format.dart';
import '../kit/copy_button.dart';
import '../kit/section.dart';
import '../report/spark.dart';
import '../theme.dart';
import 'site_icon.dart';

/// A link in a list, with its trend and clicks.
class LinkTile extends StatelessWidget {
  const LinkTile({
    super.key,
    required this.link,
    required this.onTap,
    this.count,
    this.detail,
    this.divider = true,
  });

  final Link link;
  final VoidCallback onTap;

  /// Clicks to show instead of all of them.
  final int? count;

  /// Shown below the trend, such as a share of the total.
  final String? detail;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final clicks = count ?? link.clicks;
    return Container(
      decoration: divider
          ? BoxDecoration(
              border: Border(bottom: BorderSide(color: context.tone.line)),
            )
          : null,
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    13,
                    link.sample ? gutter : 4,
                    13,
                  ),
                  child: Row(
                    children: [
                      SiteIcon(link.url, sample: link.sample),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '/${link.code}',
                              style: context.styles.strong,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              shortAddress(link.url),
                              style: context.styles.small,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (link.blocked) const BlockedBadge(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Spark(link.daily, width: 52),
                      const SizedBox(width: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 34),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              number(clicks),
                              style: context.styles.heading.inColumn,
                              semanticsLabel:
                                  '${number(clicks)} ${clicks == 1 ? 'click' : 'clicks'}',
                            ),
                            if (detail != null)
                              Text(
                                detail!,
                                style: context.styles.tiny.inColumn,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!link.sample)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CopyButton('${shortUrl(link.code)}', compact: true),
            ),
        ],
      ),
    );
  }
}
