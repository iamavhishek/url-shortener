import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/settings/settings_bloc.dart';
import '../../state/settings/settings_event.dart';
import '../../state/settings/settings_state.dart';
import '../kit/password_field.dart';
import 'part.dart';

class PasswordForm extends StatefulWidget {
  const PasswordForm({super.key});

  @override
  State<PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<PasswordForm> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  String? _problem;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _problem = _current.text.isEmpty
          ? 'Enter your current password.'
          : _next.text.length < 8
          ? 'The new password needs at least 8 characters.'
          : null;
    });
    if (_problem != null) {
      context.read<SettingsBloc>().add(const SettingsEvent.cleared());
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<SettingsBloc>().add(
      SettingsEvent.password(_current.text, _next.text),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<SettingsBloc, SettingsState>(
        listenWhen: (old, now) =>
            old.saving(SettingsPart.password) &&
            now.saved(SettingsPart.password),
        listener: (_, _) {
          // Offers to save the new password.
          TextInput.finishAutofillContext();
          _current.clear();
          _next.clear();
        },
        builder: (context, state) => AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 18,
            children: [
              PasswordField(
                label: 'Current password',
                controller: _current,
                action: TextInputAction.next,
              ),
              PasswordField(
                label: 'New password',
                controller: _next,
                fresh: true,
                onSubmitted: (_) => _submit(),
              ),
              SaveButton(
                'Change password',
                saving: state.saving(SettingsPart.password),
                error: _problem ?? state.errorOf(SettingsPart.password),
                done: state.saved(SettingsPart.password)
                    ? 'Password changed. Other devices are signed out.'
                    : null,
                onPressed: state.busy ? null : _submit,
              ),
            ],
          ),
        ),
      );
}
