import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../kit/button.dart';
import '../kit/notice.dart';
import '../kit/section.dart';
import '../theme.dart';

/// One subject on the Settings page.
class Part extends StatelessWidget {
  const Part({
    super.key,
    required this.title,
    required this.text,
    required this.child,
  });

  final String title;
  final String text;
  final Widget child;

  @override
  Widget build(BuildContext context) => Section(
    title: title,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: context.styles.bodyMuted),
          const SizedBox(height: 18),
          child,
        ],
      ),
    ),
  );
}

/// The button below a form, with how the last save went.
class SaveButton extends StatelessWidget {
  const SaveButton(
    this.label, {
    super.key,
    required this.saving,
    required this.error,
    required this.done,
    required this.onPressed,
  });

  final String label;
  final bool saving;
  final String? error;

  /// Said after a save.
  final String? done;

  /// Null while anything is being saved.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (error != null)
        ErrorText(error!, padding: const EdgeInsets.only(bottom: 16)),
      SnipButton(
        saving ? 'Saving…' : label,
        kind: ButtonKind.primary,
        onPressed: onPressed,
      ),
      if (done != null && error == null && !saving)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(
                    LucideIcons.circleCheck,
                    size: 17,
                    color: context.tone.positive,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    done!,
                    style: context.styles.small.copyWith(
                      color: context.tone.positive,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
