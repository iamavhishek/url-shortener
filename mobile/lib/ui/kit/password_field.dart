import 'package:material_ui/material_ui.dart';

import 'button.dart';
import 'field.dart';

/// A password, with a button to look at what was typed.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.label = 'Password',
    required this.controller,
    this.fresh = false,
    this.hint,
    this.action = TextInputAction.done,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;

  /// Choosing a new password rather than typing the current one.
  final bool fresh;
  final String? hint;
  final TextInputAction action;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) => SnipField(
    label: widget.label,
    placeholder: widget.fresh ? 'Choose a password' : 'Your password',
    hint: widget.hint ?? (widget.fresh ? 'At least 8 characters' : null),
    controller: widget.controller,
    obscure: !_visible,
    literal: true,
    action: widget.action,
    autofill: [
      widget.fresh ? AutofillHints.newPassword : AutofillHints.password,
    ],
    onSubmitted: widget.onSubmitted,
    end: SnipButton(
      _visible ? 'Hide' : 'Show',
      kind: ButtonKind.ghost,
      onPressed: () => setState(() => _visible = !_visible),
    ),
  );
}
