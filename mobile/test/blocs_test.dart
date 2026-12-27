import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snip/models/account.dart';
import 'package:snip/models/api_key.dart';
import 'package:snip/models/link.dart';
import 'package:snip/models/report.dart';
import 'package:snip/repo/account_repo.dart';
import 'package:snip/repo/api.dart';
import 'package:snip/repo/key_repo.dart';
import 'package:snip/repo/link_repo.dart';
import 'package:snip/repo/theme_store.dart';
import 'package:snip/state/keys/keys_state.dart';
import 'package:snip/state/links/links_bloc.dart';
import 'package:snip/state/links/links_event.dart';
import 'package:snip/state/links/links_state.dart';
import 'package:snip/state/report/report_bloc.dart';
import 'package:snip/state/report/report_event.dart';
import 'package:snip/state/report/report_state.dart';
import 'package:snip/state/session/session_bloc.dart';
import 'package:snip/state/session/session_event.dart';
import 'package:snip/state/session/session_state.dart';
import 'package:snip/state/settings/settings_bloc.dart';
import 'package:snip/state/settings/settings_event.dart';
import 'package:snip/state/settings/settings_state.dart';
import 'package:snip/state/theme_cubit.dart';

class _Api extends Mock implements Api {}

class _Accounts extends Mock implements AccountRepo {}

class _Links extends Mock implements LinkRepo {}

class KeysMock extends Mock implements KeyRepo {}

Report _report(int total) => Report(
  start: DateTime.utc(2026, 12),
  daily: [total],
  total: total,
  previous: 0,
  breakdown: const {},
);

const _link = Link(code: 'one', url: 'https://example.org', clicks: 0);
const _down = ApiException('Can’t reach Snip.', 0);

void main() {
  group('session', () {
    late _Api api;
    late StreamController<void> expired;
    setUp(() {
      api = _Api();
      expired = StreamController.broadcast();
      when(() => api.expired).thenAnswer((_) => expired.stream);
    });

    blocTest<SessionBloc, SessionState>(
      'stays signed in when the server is out of reach',
      setUp: () => when(api.restore).thenThrow(_down),
      build: () => SessionBloc(api),
      act: (bloc) => bloc.add(const SessionEvent.started()),
      expect: () => [
        const SessionState(),
        const SessionState(
          status: SessionStatus.offline,
          error: 'Can’t reach Snip.',
        ),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'keeps the form up and explains a wrong password',
      setUp: () => when(() => api.signIn('login', any()))
          .thenThrow(const ApiException('Incorrect email or password.', 401)),
      build: () => SessionBloc(api),
      seed: () => const SessionState(status: SessionStatus.guest),
      act: (bloc) =>
          bloc.add(const SessionEvent.logIn('a@example.org', 'password')),
      expect: () => [
        const SessionState(status: SessionStatus.guest, busy: true),
        const SessionState(
          status: SessionStatus.guest,
          error: 'Incorrect email or password.',
        ),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'says so when the server ended the session',
      build: () => SessionBloc(api),
      seed: () => const SessionState(
        status: SessionStatus.signedIn,
        account: Account(email: 'a@example.org'),
      ),
      act: (_) => expired.add(null),
      expect: () => [
        const SessionState(status: SessionStatus.guest, expired: true),
      ],
    );
  });

  group('settings', () {
    late _Accounts repo;
    late List<Account> saved;
    setUp(() {
      repo = _Accounts();
      saved = [];
    });

    blocTest<SettingsBloc, SettingsState>(
      'passes on the account after turning something off',
      setUp: () => when(() => repo.setEnabled(KeyKind.mcp, false)).thenAnswer(
        (_) async => const Account(email: 'a@example.org', mcpEnabled: false),
      ),
      build: () => SettingsBloc(repo, onAccount: saved.add),
      act: (bloc) => bloc.add(const SettingsEvent.enable(KeyKind.mcp, false)),
      expect: () => const [
        SettingsState(busy: true, part: SettingsPart.access),
        SettingsState(part: SettingsPart.access),
      ],
      verify: (_) => expect(saved.single.has(KeyKind.mcp), isFalse),
    );

    blocTest<SettingsBloc, SettingsState>(
      'explains a wrong password only below its own form',
      setUp: () => when(
        () => repo.changePassword('wrong', 'new-password'),
      ).thenThrow(const ApiException('That isn’t your current password.', 400)),
      build: () => SettingsBloc(repo, onAccount: saved.add),
      act: (bloc) =>
          bloc.add(const SettingsEvent.password('wrong', 'new-password')),
      verify: (bloc) {
        expect(
          bloc.state.errorOf(SettingsPart.password),
          'That isn’t your current password.',
        );
        expect(bloc.state.errorOf(SettingsPart.profile), isNull);
        expect(bloc.state.saved(SettingsPart.password), isFalse);
        expect(saved, isEmpty);
      },
    );
  });

  test('the theme is remembered', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await ThemeStore().read(), ThemeMode.system);
    final cubit = ThemeCubit(ThemeStore(), ThemeMode.system);
    await cubit.choose(ThemeMode.dark);
    expect(cubit.state, ThemeMode.dark);
    expect(await ThemeStore().read(), ThemeMode.dark);
  });

  test('a password never shows up in a log', () {
    for (final event in <Object>[
      const SettingsEvent.password('secret-one', 'secret-one'),
      const SessionEvent.logIn('a@example.org', 'secret-one'),
      const SessionEvent.register(
        firstName: 'Asha',
        lastName: 'Rai',
        email: 'a@example.org',
        phone: '',
        password: 'secret-one',
      ),
    ]) {
      expect('$event', isNot(contains('secret-one')));
    }
  });

  group('links', () {
    late _Links repo;
    setUp(() => repo = _Links());

    blocTest<LinksBloc, LinksState>(
      'puts a new link first',
      setUp: () =>
          when(() => repo.create('https://example.org', 'one'))
              .thenAnswer((_) async => _link),
      build: () => LinksBloc.guest(repo),
      act: (bloc) =>
          bloc.add(const LinksEvent.create('https://example.org', 'one')),
      expect: () => [
        const LinksState(owned: [], creating: true),
        const LinksState(owned: [_link], created: _link),
      ],
    );

    blocTest<LinksBloc, LinksState>(
      'keeps a link that could not be deleted',
      setUp: () => when(() => repo.delete('one')).thenThrow(_down),
      build: () => LinksBloc.guest(repo),
      seed: () => const LinksState(owned: [_link]),
      act: (bloc) => bloc.add(const LinksEvent.delete('one')),
      expect: () => [
        const LinksState(owned: [_link], deleting: 'one'),
        const LinksState(owned: [_link], deleteError: 'Can’t reach Snip.'),
      ],
    );
  });

  group('report', () {
    late _Links repo;
    setUp(() => repo = _Links());

    blocTest<ReportBloc, ReportState>(
      'ignores a slow answer to an earlier question',
      setUp: () {
        when(() => repo.report('', Days.week, excludeBots: false)).thenAnswer(
          (_) => Future.delayed(
            const Duration(milliseconds: 30),
            () => _report(7),
          ),
        );
        when(() => repo.report('', Days.quarter, excludeBots: false))
            .thenAnswer((_) async => _report(90));
      },
      build: () => ReportBloc(repo),
      act: (bloc) async {
        bloc.add(const ReportEvent.load(days: Days.week));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        bloc.add(const ReportEvent.load(days: Days.quarter));
      },
      wait: const Duration(milliseconds: 60),
      verify: (bloc) {
        expect(bloc.state.report?.total, 90);
        expect(bloc.state.covered, Days.quarter);
      },
    );

    blocTest<ReportBloc, ReportState>(
      'keeps the old numbers and their range when the next ones fail',
      setUp: () =>
          when(() => repo.report('', Days.week, excludeBots: false))
              .thenThrow(_down),
      build: () => ReportBloc(repo),
      seed: () => ReportState(report: _report(30)),
      act: (bloc) => bloc.add(const ReportEvent.load(days: Days.week)),
      verify: (bloc) {
        expect(bloc.state.report?.total, 30);
        expect(bloc.state.covered, Days.month);
        expect(bloc.state.error, isNotNull);
      },
    );
  });

  test('a new API key never shows up in a log', () {
    expect(
      '${const KeysState(secret: 'snip_secret')}',
      isNot(contains('snip_secret')),
    );
  });
}
