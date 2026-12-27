import 'dart:async';

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'button.dart';

/// Copies [text] and says so for a moment.
class CopyButton extends StatefulWidget {
  const CopyButton(
    this.text, {
    super.key,
    this.label = 'Copy',
    this.kind = ButtonKind.secondary,
    this.large = false,
    this.compact = false,
    this.enabled = true,
  });

  final String text;
  final String label;
  final ButtonKind kind;
  final bool large;

  /// Only the icon, for tight rows.
  final bool compact;
  final bool enabled;

  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> {
  Timer? _timer;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    await HapticFeedback.lightImpact();
    if (!mounted) return;
    _timer?.cancel();
    setState(() {
      _timer = Timer(const Duration(milliseconds: 1800), () {
        setState(() => _timer = null);
      });
    });
  }

  @override
  void didUpdateWidget(CopyButton old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copied = _timer != null;
    final icon = copied ? LucideIcons.check : LucideIcons.copy;
    final onPressed = widget.enabled ? _copy : null;
    return Semantics(
      liveRegion: copied,
      child: widget.compact
          ? SnipIconButton(
              icon,
              label: copied ? 'Copied' : 'Copy link',
              onPressed: onPressed,
            )
          : SnipButton(
              copied ? 'Copied' : widget.label,
              icon: icon,
              kind: widget.kind,
              large: widget.large,
              onPressed: onPressed,
            ),
    );
  }
}
