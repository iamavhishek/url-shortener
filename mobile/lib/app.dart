import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'models/api_key.dart';
import 'repo/account_repo.dart';
import 'repo/api.dart';
import 'repo/key_repo.dart';
import 'repo/link_repo.dart';
import 'repo/theme_store.dart';
import 'repo/visit_store.dart';
import 'state/keys/keys_bloc.dart';
import 'state/links/links_bloc.dart';
import 'state/links/links_event.dart';
import 'state/session/session_bloc.dart';
import 'state/session/session_event.dart';
import 'state/session/session_state.dart';
import 'state/settings/settings_bloc.dart';
import 'state/theme_cubit.dart';
import 'ui/activity_page.dart';
import 'ui/frame.dart';
import 'ui/home_page.dart';
import 'ui/keys_page.dart';
import 'ui/kit/button.dart';
import 'ui/kit/empty.dart';
import 'ui/kit/skeleton.dart';
import 'ui/link_page.dart';
import 'ui/links_page.dart';
import 'ui/settings_page.dart';
import 'ui/shell.dart';
import 'ui/theme.dart';
import 'ui/welcome_page.dart';

/// Shows the welcome page or the account, depending on the session. Each
/// session gets fresh state, so nothing of one account reaches the next.
class SnipApp extends StatelessWidget {
  const SnipApp({super.key, required this.api, this.theme = ThemeMode.system});

  final Api api;

  /// The theme chosen earlier on this device.
  final ThemeMode theme;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider(create: (_) => LinkRepo(api)),
      RepositoryProvider(create: (_) => KeyRepo(api)),
      RepositoryProvider(create: (_) => AccountRepo(api)),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit(ThemeStore(), theme)),
        BlocProvider(
          create: (_) => SessionBloc(api)..add(const SessionEvent.started()),
        ),
      ],
      child: BlocBuilder<SessionBloc, SessionState>(
        // The forms show what happens while logging in or out.
        buildWhen: (old, now) =>
            (old.status, old.account?.id) != (now.status, now.account?.id),
        builder: (context, session) => switch (session.status) {
          SessionStatus.starting => _app(const _Starting()),
          SessionStatus.offline => _app(_Offline(session.error ?? '')),
          SessionStatus.guest => BlocProvider(
            create: (context) => LinksBloc.guest(context.read<LinkRepo>()),
            child: _app(WelcomePage(expired: session.expired)),
          ),
          SessionStatus.signedIn => _SignedIn(
            key: ValueKey(session.account!.id),
          ),
        },
      ),
    ),
  );

  Widget _app(Widget home) => Builder(
    builder: (context) => MaterialApp(
      title: 'Snip',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: context.watch<ThemeCubit>().state,
      debugShowCheckedModeBanner: false,
      home: home,
    ),
  );
}

class _SignedIn extends StatefulWidget {
  const _SignedIn({super.key});

  @override
  State<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends State<_SignedIn> {
  late final _router = GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, pages) => Shell(pages: pages),
        branches: [
          _branch('/', (_) => const HomePage()),
          _branch(
            '/links',
            (query) => LinksPage(creating: query.containsKey('new')),
          ),
          _branch(
            '/activity',
            (query) => ActivityPage(code: query['link'] ?? ''),
          ),
          _branch('/api', (_) => const KeysPage(KeyKind.api)),
          _branch('/mcp', (_) => const KeysPage(KeyKind.mcp)),
        ],
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
      // Covers the tabs, so going back returns to where the link was opened.
      GoRoute(
        path: '/link/:code',
        builder: (_, state) => LinkPage(state.pathParameters['code']!),
      ),
    ],
  );

  StatefulShellBranch _branch(
    String path,
    Widget Function(Map<String, String> query) page,
  ) => StatefulShellBranch(
    routes: [
      GoRoute(
        path: path,
        // One page per tab: a new filter or form is not a new screen.
        pageBuilder: (_, state) => NoTransitionPage(
          key: ValueKey(path),
          child: page(state.uri.queryParameters),
        ),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            LinksBloc(context.read<LinkRepo>(), VisitStore())
              ..add(const LinksEvent.load()),
      ),
      BlocProvider(create: (context) => KeysBloc(context.read<KeyRepo>())),
      BlocProvider(
        create: (context) {
          final session = context.read<SessionBloc>();
          return SettingsBloc(
            context.read<AccountRepo>(),
            onAccount: (account) =>
                session.add(SessionEvent.accountChanged(account)),
          );
        },
      ),
    ],
    child: _Resume(
      child: MaterialApp.router(
        title: 'Snip',
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: context.watch<ThemeCubit>().state,
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
      ),
    ),
  );
}

/// Loads new clicks when the app comes back to the front.
class _Resume extends StatefulWidget {
  const _Resume({required this.child});

  final Widget child;

  @override
  State<_Resume> createState() => _ResumeState();
}

class _ResumeState extends State<_Resume> {
  late final _listener = AppLifecycleListener(
    onRestart: () => context.read<LinksBloc>().add(const LinksEvent.load()),
  );

  @override
  void initState() {
    super.initState();
    _listener;
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Starting extends StatelessWidget {
  const _Starting();

  @override
  Widget build(BuildContext context) => const Frame(
    leading: Wordmark(),
    // Taller than a small phone.
    child: SingleChildScrollView(child: BoneReport()),
  );
}

class _Offline extends StatelessWidget {
  const _Offline(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Frame(
    leading: const Wordmark(),
    child: SingleChildScrollView(
      child: Empty(
        icon: LucideIcons.cloudOff,
        title: 'You’re still signed in',
        text: message,
        action: SnipButton(
          'Try again',
          kind: ButtonKind.primary,
          onPressed: () =>
              context.read<SessionBloc>().add(const SessionEvent.started()),
        ),
      ),
    ),
  );
}
