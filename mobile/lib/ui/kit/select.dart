import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'sheet.dart';

typedef Option<T> = ({T value, String label});

/// A dropdown. Its choices open in a panel, within reach of a thumb.
class SnipSelect<T> extends StatelessWidget {
  const SnipSelect({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.wide = false,
  });

  /// What is being chosen, such as "Date range".
  final String label;
  final T value;
  final List<Option<T>> options;
  final ValueChanged<T> onChanged;

  /// Fills the width, with the arrow at the end.
  final bool wide;

  Future<void> _open(BuildContext context) async {
    // Wrapped, because null can be a real choice.
    final picked = await showSnipSheet<Option<T>>(
      context,
      title: label,
      builder: (context) => Column(
        children: [
          for (final option in options)
            SheetRow(
              label: option.label,
              selected: option.value == value,
              onTap: () => Navigator.pop(context, option),
            ),
        ],
      ),
    );
    if (picked != null && picked.value != value) onChanged(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    final current = options
        .where((option) => option.value == value)
        .firstOrNull
        ?.label;
    return Semantics(
      button: true,
      label: '$label, $current',
      excludeSemantics: true,
      onTap: () => _open(context),
      child: Material(
        color: context.tone.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          side: BorderSide(color: context.tone.line2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: controlHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
              child: Row(
                mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  Flexible(
                    fit: wide ? FlexFit.tight : FlexFit.loose,
                    child: Text(
                      current ?? '',
                      style: context.styles.button,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 16,
                    color: context.tone.text2,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One line to tap in a panel.
class SheetRow extends StatelessWidget {
  const SheetRow({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
    this.danger = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool selected;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? context.tone.negative : context.tone.text;
    return Semantics(
      selected: selected ? true : null,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(controlRadius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 19,
                  color: danger ? color : context.tone.text2,
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Text(
                  label,
                  style:
                      (selected || icon != null
                              ? context.styles.strong
                              : context.styles.body)
                          .copyWith(color: color),
                ),
              ),
              if (selected) const Icon(LucideIcons.check, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
