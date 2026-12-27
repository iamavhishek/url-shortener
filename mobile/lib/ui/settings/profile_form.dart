import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/account.dart';
import '../../state/session/session_bloc.dart';
import '../../state/session/session_state.dart';
import '../../state/settings/settings_bloc.dart';
import '../../state/settings/settings_event.dart';
import '../../state/settings/settings_state.dart';
import '../kit/field.dart';
import '../kit/password_field.dart';
import 'part.dart';

class ProfileForm extends StatefulWidget {
  const ProfileForm(this.account, {super.key});

  final Account account;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final _firstName = TextEditingController(text: widget.account.firstName);
  late final _lastName = TextEditingController(text: widget.account.lastName);
  late final _email = TextEditingController(text: widget.account.email);
  late final _phone = TextEditingController(text: widget.account.phone);
  final _password = TextEditingController();

  /// Something to fix before the form can be sent.
  String? _problem;

  bool get _moved => _email.text.trim().toLowerCase() != widget.account.email;

  @override
  void dispose() {
    for (final field in [_firstName, _lastName, _email, _phone, _password]) {
      field.dispose();
    }
    super.dispose();
  }

  /// Shows what the server made of it, such as a phone number without spaces.
  void _show(Account account) {
    _firstName.text = account.firstName;
    _lastName.text = account.lastName;
    _email.text = account.email;
    _phone.text = account.phone;
    _password.clear();
  }

  void _submit() {
    setState(() {
      _problem = _firstName.text.trim().isEmpty
          ? 'Enter your first name.'
          : _lastName.text.trim().isEmpty
          ? 'Enter your last name.'
          : !_email.text.contains('@')
          ? 'Enter a valid email address.'
          : _moved && _password.text.isEmpty
          ? 'Enter your current password to change your email.'
          : null;
    });
    if (_problem != null) {
      // An older "Profile saved" would contradict the problem.
      context.read<SettingsBloc>().add(const SettingsEvent.cleared());
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<SettingsBloc>().add(
      SettingsEvent.profile(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        password: _moved ? _password.text : '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocListener<SessionBloc, SessionState>(
    // A switch changes the account too, and must not undo what is typed here.
    listenWhen: (old, now) =>
        now.account != null && _profile(old.account) != _profile(now.account),
    listener: (_, state) => _show(state.account!),
    child: BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 12,
            children: [
              Expanded(
                child: SnipField(
                  label: 'First name',
                  placeholder: 'Maya',
                  controller: _firstName,
                  keyboard: TextInputType.name,
                  action: TextInputAction.next,
                  autofill: const [AutofillHints.givenName],
                  capitalize: true,
                  literal: true,
                  maxLength: 60,
                ),
              ),
              Expanded(
                child: SnipField(
                  label: 'Last name',
                  placeholder: 'Sharma',
                  controller: _lastName,
                  keyboard: TextInputType.name,
                  action: TextInputAction.next,
                  autofill: const [AutofillHints.familyName],
                  capitalize: true,
                  literal: true,
                  maxLength: 60,
                ),
              ),
            ],
          ),
          SnipField(
            label: 'Email',
            placeholder: 'you@example.com',
            controller: _email,
            keyboard: TextInputType.emailAddress,
            action: TextInputAction.next,
            autofill: const [AutofillHints.email],
            literal: true,
            onChanged: (_) => setState(() {}),
          ),
          if (_moved)
            PasswordField(
              label: 'Current password',
              hint: 'Needed because you log in with your email.',
              controller: _password,
              action: TextInputAction.next,
            ),
          SnipField(
            label: 'Phone',
            optional: true,
            placeholder: '+1 555 010 0199',
            controller: _phone,
            keyboard: TextInputType.phone,
            action: TextInputAction.done,
            autofill: const [AutofillHints.telephoneNumber],
            literal: true,
            maxLength: 30,
          ),
          SaveButton(
            'Save profile',
            saving: state.saving(SettingsPart.profile),
            error: _problem ?? state.errorOf(SettingsPart.profile),
            done: state.saved(SettingsPart.profile) ? 'Profile saved' : null,
            onPressed: state.busy ? null : _submit,
          ),
        ],
      ),
    ),
  );
}

(String, String, String, String)? _profile(Account? account) => account == null
    ? null
    : (account.firstName, account.lastName, account.email, account.phone);
