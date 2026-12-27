import 'package:material_ui/material_ui.dart';

import 'kit/button.dart';
import 'web_page.dart';

/// The small print, which lives on the website.
class WebLinks extends StatelessWidget {
  const WebLinks({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    children: [
      SnipButton(
        'Privacy policy',
        kind: ButtonKind.ghost,
        onPressed: () => openWebPage('/privacy'),
      ),
      SnipButton(
        'Report a link',
        kind: ButtonKind.ghost,
        onPressed: () => openWebPage('/report'),
      ),
    ],
  );
}
