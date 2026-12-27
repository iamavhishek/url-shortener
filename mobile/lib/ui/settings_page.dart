import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../core/server.dart';
import '../models/account.dart';
import '../models/api_key.dart';
import '../state/session/session_bloc.dart';
import '../state/session/session_event.dart';
import '../state/session/session_state.dart';
import '../state/settings/settings_bloc.dart';
import '../state/settings/settings_event.dart';
import '../state/settings/settings_state.dart';
import 'frame.dart';
import 'kit/button.dart';
import 'kit/notice.dart';
import 'kit/section.dart';
import 'kit/sheet.dart';
import 'kit/switch.dart';
import 'web_links.dart';
import 'settings/part.dart';
import 'settings/password_form.dart';
import 'settings/profile_form.dart';
import 'settings/theme_choice.dart';
import 'theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const SettingsEvent.cleared());
  }

  void _logOut() {
    context.read<SessionBloc>().add(const SessionEvent.errorCleared());
    showSnipSheet<void>(
      context,
      title: 'Log out?',
      builder: (_) => const _LogOut(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<SessionBloc>().state.account;
    return Frame(
      leading: Transform.translate(
        offset: const Offset(-10, 0),
        child: SnipButton(
          'Back',
          icon: LucideIcons.chevronLeft,
          kind: ButtonKind.ghost,
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      // Gone for a moment while logging out.
      child: account == null
          ? const SizedBox()
          : ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewPaddingOf(context).bottom,
              ),
              // Built at once, so a form keeps what was typed off screen.
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PageHead(title: 'Settings', text: account.email),
                    Part(
                      title: 'Profile',
                      text: 'Your name and how to reach you.',
                      child: ProfileForm(account),
                    ),
                    const Part(
                      title: 'Password',
                      text: 'Changing it signs you out everywhere except here.',
                      child: PasswordForm(),
                    ),
                    Part(
                      title: 'API and MCP',
                      text: 'Turn one off and your keys stop working there right away. Turn it on again and they’re back.',
                      child: _Switches(account),
                    ),
                    const Part(
                      title: 'Theme',
                      text: 'Remembered on this device.',
                      child: ThemeChoice(),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        gutter,
                        24,
                        gutter,
                        28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SnipButton(
                            'Log out',
                            icon: LucideIcons.logOut,
                            large: true,
                            onPressed: _logOut,
                          ),
                          const SizedBox(height: 10),
                          const WebLinks(),
                          const SizedBox(height: 4),
                          Text(
                            'Connected to ${server.authority}',
                            style: context.styles.tiny,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _Switches extends StatelessWidget {
  const _Switches(this.account);

  final Account account;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _row(
              context,
              KeyKind.api,
              'Create links and read clicks from your own code.',
              state,
            ),
            const SizedBox(height: 12),
            _row(
              context,
              KeyKind.mcp,
              'Let AI assistants such as Claude use your links.',
              state,
            ),
            if (state.errorOf(SettingsPart.access) case final error?)
              ErrorText(error),
          ],
        ),
      );

  Widget _row(
    BuildContext context,
    KeyKind kind,
    String text,
    SettingsState state,
  ) {
    final on = account.has(kind);
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(kind.label, style: context.styles.strong),
                Text(text, style: context.styles.small),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SnipSwitch(
            label: on ? 'On' : 'Off',
            value: on,
            onChanged: state.busy
                ? null
                : (on) => context.read<SettingsBloc>().add(
                    SettingsEvent.enable(kind, on),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Logging out replaces the whole app, this panel included.
class _LogOut extends StatelessWidget {
  const _LogOut();

  @override
  Widget build(BuildContext context) => BlocBuilder<SessionBloc, SessionState>(
    builder: (context, state) => ConfirmBody(
      action: state.busy ? 'Logging out…' : 'Log out',
      kind: ButtonKind.primary,
      busy: state.busy,
      error: state.error,
      onConfirm: () =>
          context.read<SessionBloc>().add(const SessionEvent.logOut()),
      text: const TextSpan(
        text: 'You’ll need your password to log in again. Your links keep working.',
      ),
    ),
  );
}
