import 'package:material_ui/material_ui.dart';

import '../theme.dart';

enum ButtonKind { primary, secondary, ghost, danger }

class SnipButton extends StatelessWidget {
  const SnipButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.kind = ButtonKind.secondary,
    this.icon,
    this.trailing,
    this.large = false,
  });

  final String label;

  /// Null turns the button off.
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final IconData? icon;
  final IconData? trailing;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color pressed, Color ink) = switch (kind) {
      ButtonKind.primary => (
        context.tone.text,
        context.tone.accentPressed,
        context.tone.surface,
      ),
      ButtonKind.secondary => (
        context.tone.surface,
        context.tone.fill,
        context.tone.text,
      ),
      ButtonKind.ghost => (
        Colors.transparent,
        context.tone.fill,
        context.tone.text2,
      ),
      ButtonKind.danger => (
        context.tone.danger,
        context.tone.dangerPressed,
        Colors.white,
      ),
    };
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        animationDuration: const Duration(milliseconds: 80),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.pressed) ? pressed : fill,
        ),
        foregroundColor: WidgetStatePropertyAll(ink),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        minimumSize: WidgetStatePropertyAll(
          Size(0, large ? 50 : controlHeight),
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: kind == ButtonKind.ghost ? 10 : (large ? 20 : 15),
            vertical: 8,
          ),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
            side: kind == ButtonKind.secondary
                ? BorderSide(color: context.tone.line2)
                : BorderSide.none,
          ),
        ),
        textStyle: WidgetStatePropertyAll(
          large
              ? context.styles.button.copyWith(fontSize: 15)
              : context.styles.button,
        ),
      ),
      child: Opacity(
        opacity: onPressed == null ? 0.6 : 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17),
              const SizedBox(width: 7),
            ],
            Flexible(child: Text(label, textAlign: TextAlign.center)),
            if (trailing != null) ...[
              const SizedBox(width: 7),
              Icon(trailing, size: 17),
            ],
          ],
        ),
      ),
    );
  }
}

class SnipIconButton extends StatelessWidget {
  const SnipIconButton(
    this.icon, {
    super.key,
    required this.label,
    required this.onPressed,
    this.bordered = false,
    this.primary = false,
  });

  final IconData icon;

  /// Read by screen readers, and shown on a long press.
  final String label;
  final VoidCallback? onPressed;
  final bool bordered;
  final bool primary;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: label,
    icon: Icon(icon, size: 19),
    style: ButtonStyle(
      fixedSize: const WidgetStatePropertyAll(Size.square(controlHeight)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: WidgetStatePropertyAll(
        primary
            ? context.tone.surface
            : (bordered ? context.tone.text : context.tone.text2),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        final pressed = states.contains(WidgetState.pressed);
        if (primary) {
          return pressed ? context.tone.accentPressed : context.tone.text;
        }
        if (pressed) return context.tone.fill;
        return bordered ? context.tone.surface : Colors.transparent;
      }),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          side: bordered && !primary
              ? BorderSide(color: context.tone.line2)
              : BorderSide.none,
        ),
      ),
    ),
  );
}
