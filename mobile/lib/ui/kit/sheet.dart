import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'button.dart';
import 'notice.dart';

/// Opens a panel from the bottom, for a short task on top of the page.
Future<T?> showSnipSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  backgroundColor: context.tone.surface,
  barrierColor: context.tone.barrier,
  constraints: const BoxConstraints(maxWidth: 520),
  shape: RoundedRectangleBorder(
    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
    // A shadow doesn't show on black, so an edge sets the panel apart.
    side: context.tone.dark
        ? BorderSide(color: context.tone.line2)
        : BorderSide.none,
  ),
  builder: (context) => Padding(
    // Keeps the panel above the keyboard.
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(gutter, 12, gutter, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: context.styles.sheet),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(12, 0),
                  child: SnipIconButton(
                    LucideIcons.x,
                    label: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            builder(context),
          ],
        ),
      ),
    ),
  ),
);

/// Asks before going ahead.
class ConfirmBody extends StatelessWidget {
  const ConfirmBody({
    super.key,
    required this.text,
    required this.action,
    required this.busy,
    required this.error,
    required this.onConfirm,
    this.kind = ButtonKind.danger,
  });

  final InlineSpan text;
  final String action;
  final bool busy;
  final String? error;
  final VoidCallback onConfirm;

  /// Danger is for what can't be undone.
  final ButtonKind kind;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text.rich(text, style: context.styles.bodyMuted),
      if (error != null) ErrorText(error!),
      const SizedBox(height: 20),
      SnipButton(
        action,
        kind: kind,
        large: true,
        onPressed: busy ? null : onConfirm,
      ),
      const SizedBox(height: 8),
      SnipButton(
        'Cancel',
        large: true,
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );
}
