import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The linked site's own icon, or its first letter when it has none. It comes
/// straight from the site, so no icon service learns about the links.
class SiteIcon extends StatelessWidget {
  const SiteIcon(this.url, {super.key, this.sample = false, this.size = 38});

  final String url;

  /// Sample links point at sites that don't exist.
  final bool sample;
  final double size;

  @override
  Widget build(BuildContext context) {
    final site = Uri.tryParse(url);
    final host = site != null && site.host.isNotEmpty ? site.host : url;
    final name = host.replaceFirst(RegExp(r'^www\.'), '');
    final letter = Text(
      name.isEmpty ? '' : name[0].toUpperCase(),
      style: context.styles.label.copyWith(color: context.tone.text2),
      textScaler: TextScaler.noScaling,
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.tone.surface,
          borderRadius: BorderRadius.circular(controlRadius),
          border: Border.all(color: context.tone.line),
        ),
        child: sample || site == null || !site.hasAuthority
            ? letter
            : Image.network(
                site.resolve('/favicon.ico').toString(),
                width: 20,
                height: 20,
                cacheWidth: 64,
                errorBuilder: (_, _, _) => letter,
                frameBuilder: (_, child, frame, _) =>
                    frame == null ? letter : child,
              ),
      ),
    );
  }
}

/// An address without the parts nobody reads.
String shortAddress(String url) => url
    .replaceFirst(RegExp(r'^https?://(www\.)?'), '')
    .replaceFirst(RegExp(r'/$'), '');
