import 'package:material_ui/material_ui.dart';

import '../theme.dart';

typedef Fact = ({String name, String text, bool code});

/// Names with an explanation below each.
class Facts extends StatelessWidget {
  const Facts(this.facts, {super.key});

  final List<Fact> facts;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (:name, :text, :code) in facts)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: context.styles.small),
              Text(
                text,
                style: code ? context.styles.code : context.styles.body,
              ),
            ],
          ),
        ),
    ],
  );
}
