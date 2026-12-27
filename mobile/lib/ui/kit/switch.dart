import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class SnipSwitch extends StatelessWidget {
  const SnipSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;

  /// Null turns the switch off for a moment.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: controlHeight),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 36,
                height: 22,
                padding: const EdgeInsets.all(3),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: value ? context.tone.text : context.tone.mute,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.tone.surface,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 16),
                ),
              ),
              const SizedBox(width: 9),
              Text(
                label,
                style: context.styles.label.copyWith(color: context.tone.text2),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
