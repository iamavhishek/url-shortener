import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Something went wrong. Screen readers announce it.
class ErrorText extends StatelessWidget {
  const ErrorText(
    this.message, {
    super.key,
    this.padding = const EdgeInsets.only(top: 10),
  });

  final String message;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: context.styles.small.copyWith(color: context.tone.negative),
      ),
    ),
  );
}
