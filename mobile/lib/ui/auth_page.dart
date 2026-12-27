import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../state/session/session_bloc.dart';
import '../state/session/session_event.dart';
import '../state/session/session_state.dart';
import 'frame.dart';
import 'kit/button.dart';
import 'kit/field.dart';
import 'kit/notice.dart';
import 'kit/password_field.dart';
import 'feature_slider.dart';
import 'theme.dart';
import 'web_page.dart';

void openAuth(BuildContext context, {required bool login}) =>
    Navigator.push(context, _route(login: login));

Route<void> _route({required bool login, String email = ''}) =>
    MaterialPageRoute(
      builder: (_) => AuthPage(login: login, email: email),
    );

/// Log in, or sign up.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.login, this.email = ''});

  final bool login;

  /// What was typed on the other page.
  final String email;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  late final _email = TextEditingController(text: widget.email);
  final _phone = TextEditingController();
  final _password = TextEditingController();

  /// Something to fix before the form can be sent.
  String? _problem;

  @override
  void initState() {
    super.initState();
    context.read<SessionBloc>().add(const SessionEvent.errorCleared());
  }

  @override
  void dispose() {
    for (final field in [_firstName, _lastName, _email, _phone, _password]) {
      field.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final firstName = _firstName.text.trim();
    final lastName = _lastName.text.trim();
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _problem = !widget.login && firstName.isEmpty
          ? 'Enter your first name.'
          : !widget.login && lastName.isEmpty
          ? 'Enter your last name.'
          : !email.contains('@')
          ? 'Enter a valid email address.'
          : password.length < 8
          ? 'The password has at least 8 characters.'
          : null;
    });
    if (_problem != null) return;
    context.read<SessionBloc>().add(
      widget.login
          ? SessionEvent.logIn(email, password)
          : SessionEvent.register(
              firstName: firstName,
              lastName: lastName,
              email: email,
              phone: _phone.text.trim(),
              password: password,
            ),
    );
  }

  // Signing in replaces the whole app, this page included.
  @override
  Widget build(BuildContext context) => BlocConsumer<SessionBloc, SessionState>(
    listenWhen: (_, now) => now.status == SessionStatus.signedIn,
    // Offers to save the password.
    listener: (_, _) => TextInput.finishAutofillContext(),
    builder: (context, state) => Frame(
      leading: Transform.translate(
        offset: const Offset(-10, 0),
        child: SnipButton(
          'Back',
          icon: LucideIcons.chevronLeft,
          kind: ButtonKind.ghost,
          onPressed: () => Navigator.pop(context),
        ),
      ),
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(gutter, 26, gutter, 14),
                  child: _form(state),
                ),
              ),
            ),
          ),
          // Fills whatever the form leaves of the screen.
          SliverFillRemaining(
            hasScrollBody: false,
            child: Container(
              alignment: Alignment.center,
              padding: EdgeInsets.fromLTRB(
                0,
                24,
                0,
                20 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              decoration: BoxDecoration(
                color: context.tone.hover,
                border: Border(top: BorderSide(color: context.tone.line)),
              ),
              child: const FeatureSlider(),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _form(SessionState state) => AutofillGroup(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.login ? 'Log in' : 'Create your account',
            style: context.styles.title,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.login
              ? 'Your links and their clicks are waiting.'
              : 'Save your links and see who clicks them. It’s free.',
          style: context.styles.bodyMuted,
        ),
        const SizedBox(height: 26),
        if (!widget.login) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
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
              const SizedBox(width: 12),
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
          const SizedBox(height: 18),
        ],
        SnipField(
          label: 'Email',
          placeholder: 'you@example.com',
          controller: _email,
          keyboard: TextInputType.emailAddress,
          action: TextInputAction.next,
          autofill: const [AutofillHints.email],
          literal: true,
        ),
        const SizedBox(height: 18),
        if (!widget.login) ...[
          SnipField(
            label: 'Phone',
            optional: true,
            placeholder: '+1 555 010 0199',
            controller: _phone,
            keyboard: TextInputType.phone,
            action: TextInputAction.next,
            autofill: const [AutofillHints.telephoneNumber],
            literal: true,
            maxLength: 30,
          ),
          const SizedBox(height: 18),
        ],
        PasswordField(
          controller: _password,
          fresh: !widget.login,
          onSubmitted: (_) => _submit(),
        ),
        if (widget.login)
          Align(
            alignment: Alignment.centerRight,
            child: Transform.translate(
              offset: const Offset(10, 0),
              child: SnipButton(
                'Forgot password?',
                kind: ButtonKind.ghost,
                onPressed: () => openWebPage('/forgot'),
              ),
            ),
          ),
        if (_problem ?? state.error case final error?) ErrorText(error),
        SizedBox(height: widget.login ? 10 : 22),
        SnipButton(
          state.busy
              ? 'Please wait…'
              : widget.login
              ? 'Log in'
              : 'Create account',
          kind: ButtonKind.primary,
          large: true,
          onPressed: state.busy ? null : _submit,
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              widget.login ? 'New to Snip?' : 'Already have an account?',
              style: context.styles.bodyMuted,
            ),
            SnipButton(
              widget.login ? 'Sign up' : 'Log in',
              kind: ButtonKind.ghost,
              onPressed: state.busy
                  ? null
                  : () => Navigator.pushReplacement(
                      context,
                      _route(login: !widget.login, email: _email.text),
                    ),
            ),
          ],
        ),
      ],
    ),
  );
}
