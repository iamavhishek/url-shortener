import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/theme_cubit.dart';
import '../theme.dart';

const _themes = [
  (ThemeMode.system, 'System'),
  (ThemeMode.light, 'Light'),
  (ThemeMode.dark, 'Dark'),
];

class ThemeChoice extends StatelessWidget {
  const ThemeChoice({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<ThemeCubit>().state;
    return Row(
      spacing: 10,
      children: [
        for (final (mode, label) in _themes)
          Expanded(child: _option(context, mode, label, mode == current)),
      ],
    );
  }

  Widget _option(
    BuildContext context,
    ThemeMode mode,
    String label,
    bool selected,
  ) => MergeSemantics(
    child: Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.read<ThemeCubit>().choose(mode),
        child: Column(
          children: [
            Container(
              height: 68,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(controlRadius + 2),
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(controlRadius + 2),
                border: Border.all(
                  color: selected ? context.tone.text : context.tone.line2,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (mode != ThemeMode.dark) Expanded(child: _Art(Tone.light)),
                  if (mode != ThemeMode.light)
                    Expanded(child: _Art(Tone.night)),
                ],
              ),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: context.styles.label.copyWith(
                color: selected ? context.tone.text : context.tone.text2,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}

/// A tiny page in the colours of a theme.
class _Art extends StatelessWidget {
  const _Art(this.tone);

  final Tone tone;

  @override
  Widget build(BuildContext context) => Container(
    color: tone.page,
    padding: const EdgeInsets.only(left: 10, top: 12),
    child: Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: tone.surface,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(6)),
        border: Border.all(color: tone.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 7,
        children: [_line(tone.text, 0.6), _line(tone.data, 0.9)],
      ),
    ),
  );

  Widget _line(Color color, double width) => FractionallySizedBox(
    widthFactor: width,
    child: Container(
      height: 4,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}
