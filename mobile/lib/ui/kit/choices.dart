import 'package:material_ui/material_ui.dart';

import '../theme.dart';

typedef Choice<T> = ({T value, String label, String text});

/// One of a few options that each need a line of explanation.
class Choices<T> extends StatelessWidget {
  const Choices({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<Choice<T>> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: context.styles.label),
      const SizedBox(height: 7),
      Container(
        clipBehavior: Clip.antiAlias,
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: context.tone.line2),
          borderRadius: BorderRadius.circular(controlRadius),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(controlRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, option) in options.indexed) ...[
              if (i > 0) Divider(height: 1, color: context.tone.line),
              _option(context, option),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _option(BuildContext context, Choice<T> option) {
    final selected = option.value == value;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: InkWell(
          onTap: () => onChanged(option.value),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  margin: const EdgeInsets.only(top: 2, right: 11),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? context.tone.text : context.tone.line2,
                      width: selected ? 5.5 : 1.5,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option.label, style: context.styles.strong),
                      Text(option.text, style: context.styles.small),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
