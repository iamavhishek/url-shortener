import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class SnipField extends StatelessWidget {
  const SnipField({
    super.key,
    this.label,
    this.optional = false,
    this.hint,
    this.placeholder,
    this.prefix,
    this.icon,
    this.end,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.keyboard,
    this.action,
    this.autofill,
    this.obscure = false,
    this.autofocus = false,
    this.literal = false,
    this.capitalize = false,
    this.maxLength,
    this.semanticLabel,
  });

  final String? label;
  final bool optional;

  /// A line of help below the field.
  final String? hint;
  final String? placeholder;

  /// Fixed text before what is typed.
  final String? prefix;
  final IconData? icon;

  /// A small button at the end of the field.
  final Widget? end;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboard;
  final TextInputAction? action;
  final Iterable<String>? autofill;
  final bool obscure;
  final bool autofocus;

  /// Addresses and names that the keyboard must not correct.
  final bool literal;

  /// Starts each word with a capital, for names.
  final bool capitalize;
  final int? maxLength;

  /// Names a field that has no visible label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: color, width: width),
        );
    final field = Semantics(
      label: label ?? semanticLabel,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        keyboardType: keyboard,
        textInputAction: action,
        autofillHints: autofill,
        obscureText: obscure,
        autofocus: autofocus,
        autocorrect: !literal && !obscure,
        enableSuggestions: !literal && !obscure,
        textCapitalization: capitalize
            ? TextCapitalization.words
            : TextCapitalization.none,
        inputFormatters: [
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],
        style: context.styles.body.copyWith(fontSize: 16),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: context.styles.body.copyWith(
            fontSize: 16,
            color: context.tone.hint,
          ),
          isDense: true,
          filled: true,
          fillColor: context.tone.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 13,
          ),
          prefixIcon: icon != null
              ? Padding(
                  padding: const EdgeInsets.only(left: 13, right: 9),
                  child: Icon(icon, size: 18, color: context.tone.text2),
                )
              : prefix != null
              ? Padding(
                  padding: const EdgeInsets.only(left: 13),
                  child: Text(
                    prefix!,
                    style: context.styles.body.copyWith(
                      fontSize: 16,
                      color: context.tone.text2,
                    ),
                  ),
                )
              : null,
          prefixIconConstraints: const BoxConstraints(),
          suffixIcon: end,
          suffixIconConstraints: const BoxConstraints(minHeight: 44),
          enabledBorder: border(context.tone.line2),
          focusedBorder: border(context.tone.text, 1.5),
        ),
      ),
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              text: label,
              children: [
                if (optional)
                  TextSpan(
                    text: ' (optional)',
                    style: context.styles.small.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
            style: context.styles.label,
          ),
        ),
        const SizedBox(height: 7),
        field,
        if (hint != null) ...[
          const SizedBox(height: 6),
          Text(hint!, style: context.styles.tiny),
        ],
      ],
    );
  }
}
