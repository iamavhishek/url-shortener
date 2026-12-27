import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/api_key.dart';
import '../../state/settings/settings_bloc.dart';
import '../../state/settings/settings_event.dart';
import '../../state/settings/settings_state.dart';
import '../kit/button.dart';
import '../kit/empty.dart';

/// Stands in for the API or MCP page while it is off in Settings.
class TurnedOff extends StatelessWidget {
  const TurnedOff(this.kind, {super.key});

  final KeyKind kind;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SettingsBloc, SettingsState>(
    builder: (context, state) => Empty(
      icon: LucideIcons.powerOff,
      title: '${kind.label} is turned off',
      text:
          state.errorOf(SettingsPart.access) ??
          'Your keys are kept. They work here again as soon as you turn it on.',
      action: SnipButton(
        'Turn on ${kind.label}',
        kind: ButtonKind.primary,
        onPressed: state.busy
            ? null
            : () => context.read<SettingsBloc>().add(
                SettingsEvent.enable(kind, true),
              ),
      ),
    ),
  );
}
