import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'skeleton.dart';

/// Explains an empty place and offers the next step, on top of a faint outline
/// of what will be there.
class Empty extends StatelessWidget {
  const Empty({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.action,
    this.outline = true,
  });

  final IconData icon;
  final String title;
  final String text;
  final Widget? action;
  final bool outline;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: const EdgeInsets.symmetric(horizontal: gutter, vertical: 40),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      constraints: const BoxConstraints(maxWidth: 360),
      decoration: outline
          ? BoxDecoration(
              color: context.tone.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.tone.line),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F14161E),
                  blurRadius: 32,
                  spreadRadius: -8,
                  offset: Offset(0, 14),
                ),
              ],
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.tone.surface,
              borderRadius: BorderRadius.circular(controlRadius),
              border: Border.all(color: context.tone.line2),
            ),
            child: Icon(icon, size: 20),
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              title,
              style: context.styles.heading.copyWith(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            text,
            style: context.styles.bodyMuted,
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    );
    if (!outline) return Center(child: card);
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: ClipRect(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (box) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xB3000000), Color(0x00000000)],
                ).createShader(box),
                child: const OverflowBox(
                  alignment: Alignment.topCenter,
                  maxHeight: double.infinity,
                  child: BoneRows(count: 8),
                ),
              ),
            ),
          ),
        ),
        card,
      ],
    );
  }
}
