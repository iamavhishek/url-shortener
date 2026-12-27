import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'button.dart';

/// A part of a page, separated from the next one by a hairline.
class Section extends StatelessWidget {
  const Section({
    super.key,
    this.title,
    this.action,
    this.onAction,
    required this.child,
  });

  final String? title;

  /// A quiet button beside the title, such as "See all".
  final String? action;
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.tone.line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 10, 10, 4),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: controlHeight),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title!, style: context.styles.heading),
                    ),
                  ),
                  if (action != null)
                    SnipButton(
                      action!,
                      kind: ButtonKind.ghost,
                      onPressed: onAction,
                    ),
                ],
              ),
            ),
          ),
        child,
      ],
    ),
  );
}

/// The title at the top of a page.
class PageHead extends StatelessWidget {
  const PageHead({
    super.key,
    required this.title,
    required this.text,
    this.sample = false,
    this.action,
  });

  final String title;
  final String text;
  final bool sample;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(gutter, 22, gutter, 20),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.tone.line)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: context.styles.title),
              ),
              const SizedBox(height: 4),
              Text(text, style: context.styles.bodyMuted),
              if (sample) const SampleBadge(),
            ],
          ),
        ),
        if (action != null) ...[const SizedBox(width: 16), action!],
      ],
    ),
  );
}

class SampleBadge extends StatelessWidget {
  const SampleBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: context.tone.fill,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      'Sample data',
      style: context.styles.tiny.copyWith(color: context.tone.text),
    ),
  );
}
