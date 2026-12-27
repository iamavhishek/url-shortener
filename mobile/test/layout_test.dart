import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snip/app.dart';
import 'package:snip/core/server.dart';
import 'package:snip/repo/api.dart';

import 'fakes.dart';

/// Walks through the app with sample data. A test fails by itself when
/// anything overflows.
void main() {
  // The test font is much wider than the real one.
  setUpAll(
    () => (FontLoader(
      'Onest',
    )..addFont(rootBundle.load('assets/fonts/Onest.ttf'))).load(),
  );

  const phone = Size(320, 568);
  const tablet = Size(1024, 768);

  for (final (name, size, scale) in [
    ('a small phone', phone, 1.0),
    ('a small phone with large text', phone, 2.0),
    ('a tablet', tablet, 1.0),
  ]) {
    testWidgets('everything fits on $name', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final keys = <Map<String, Object?>>[];
      final account = <String, Object?>{'email': 'person@example.org'};
      final fake = FakeServer((request) {
        final path = request.uri.path;
        if (path.endsWith('/refresh') || path.endsWith('/login')) {
          return session('access', 'refresh');
        }
        if (path.endsWith('/register')) {
          return problem(409, 'That email is taken.');
        }
        if (request.method == 'PUT') {
          account.addAll(switch (request.data) {
            {'mcp': final bool on} => {'mcpEnabled': on},
            final Map<String, Object?> form => {...form}..remove('password'),
            _ => const {},
          });
          return json(account);
        }
        if (path.endsWith('/keys')) {
          if (request.method == 'GET') return json(keys);
          keys.add({
            'id': 1,
            'kind': 'mcp',
            'name': 'Assistant',
            'prefix': 'snip_abc',
            'access': 'read',
            'created': '2026-01-01T00:00:00Z',
            'lastUsed': null,
          });
          return json({...keys.single, 'key': 'snip_abcdef'}, status: 201);
        }
        if (path.endsWith('/logout')) return json(null, status: 204);
        return json(const <Object>[]);
      });

      // The loading shimmer never settles.
      Future<void> wait() async {
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> tapOn(Finder finder) async {
        // A field that was just typed in is still scrolling into view.
        await wait();
        await tester.ensureVisible(finder.first);
        await wait();
        await tester.tap(finder.first);
        await wait();
      }

      // A long page only builds what is near the screen.
      Future<void> scrollTo(Finder finder) async {
        while (finder.evaluate().isEmpty) {
          await tester.drag(
            find.byType(Scrollable).hitTestable().first,
            const Offset(0, -200),
          );
          await wait();
        }
      }

      Future<void> readAll() async {
        for (var i = 0; i < 12; i++) {
          await tester.drag(
            find.byType(Scrollable).hitTestable().first,
            const Offset(0, -400),
          );
          await wait();
        }
        for (var i = 0; i < 12; i++) {
          await tester.drag(
            find.byType(Scrollable).hitTestable().first,
            const Offset(0, 400),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
        await wait();
      }

      await tester.pumpWidget(
        SnipApp(
          api: Api(
            Uri.parse('http://snip.test'),
            MemoryTokens(),
            adapter: fake,
          ),
        ),
      );
      await wait();
      await readAll();

      // What was typed moves along between the two pages.
      await tapOn(find.text('Log in'));
      await tester.enterText(find.byType(EditableText).first, 'a@example.org');
      await tapOn(find.text('Sign up'));
      expect(find.text('a@example.org'), findsOne);
      final form = find.byType(EditableText);
      await tester.enterText(form.at(0), 'Asha');
      await tapOn(find.text('Create account'));
      expect(find.text('Enter your last name.'), findsOne);
      await tester.enterText(form.at(1), 'Rai');
      await tester.enterText(form.at(3), '+1 555 010 0199');
      await tester.enterText(form.at(4), 'password');
      await tapOn(find.text('Create account'));
      expect(fake.requests.last.data, {
        'firstName': 'Asha',
        'lastName': 'Rai',
        'email': 'a@example.org',
        'phone': '+1 555 010 0199',
        'password': 'password',
      });
      expect(find.text('That email is taken.'), findsOne);
      await tapOn(find.text('Back'));
      await tapOn(find.text('Log in'));
      expect(find.text('Forgot password?'), findsOne);
      final fields = find.descendant(
        of: find.byType(AutofillGroup),
        matching: find.byType(EditableText),
      );
      await tester.enterText(fields.at(0), 'a@example.org');
      await tester.enterText(fields.at(1), 'password');
      await tapOn(find.text('Log in').last);

      expect(find.text('Let’s get your first click'), findsOne);
      await readAll();
      for (final tab in ['Links', 'Activity', 'API', 'MCP', 'Home']) {
        await tapOn(find.text(tab));
        await readAll();
      }

      // Every app has its own setup.
      await tapOn(find.text('MCP'));
      await scrollTo(find.text('Claude Code'));
      await tapOn(find.text('Claude Code'));
      await tapOn(find.text('Kiro'));
      expect(find.textContaining('~/.kiro/settings/mcp.json'), findsOne);
      expect(find.textContaining('"url": "$server/mcp"'), findsOne);
      // Back to the top.
      await readAll();

      await tapOn(find.text('Create key'));
      await tester.enterText(find.byType(EditableText).last, 'Assistant');
      await tapOn(find.text('Read only'));
      await tapOn(find.text('Create key').last);
      expect(fake.requests.last.data, {
        'kind': 'mcp',
        'name': 'Assistant',
        'access': 'read',
      });
      expect(find.text('snip_abcdef'), findsOne);
      await tapOn(find.text('Done'));
      await readAll();
      expect(find.text('Assistant'), findsOne);
      // It is no API key.
      await tapOn(find.text('API'));
      expect(find.text('Assistant'), findsNothing);
      expect(find.text('Use Snip from your own code'), findsOne);

      await tapOn(find.byTooltip('Settings'));
      await readAll();
      final profile = find.byType(EditableText);
      await tester.enterText(profile.at(0), 'Asha');
      await tester.enterText(profile.at(1), 'Rai');
      // Only a new email needs the password.
      await tester.enterText(profile.at(2), 'new@example.org');
      await tapOn(find.text('Save profile'));
      expect(
        find.text('Enter your current password to change your email.'),
        findsOne,
      );
      await tester.enterText(profile.at(3), 'password');
      await tapOn(find.text('Save profile'));
      expect(fake.requests.last.data, {
        'firstName': 'Asha',
        'lastName': 'Rai',
        'email': 'new@example.org',
        'phone': '',
        'password': 'password',
      });
      expect(find.text('Profile saved'), findsOne);
      // The current password field is gone again.
      expect(profile, findsNWidgets(6));

      await tester.enterText(profile.at(4), '');
      await tester.enterText(find.byType(EditableText).at(5), 'short');
      await tapOn(find.text('Change password'));
      expect(find.text('Enter your current password.'), findsOne);

      // Turned off, MCP leaves the bar.
      await tapOn(find.text('On').last);
      expect(fake.requests.last.data, {'mcp': false});
      expect(find.text('Off'), findsOne);
      await tapOn(find.text('Dark'));
      await readAll();
      await tapOn(find.text('Back'));
      expect(find.text('MCP'), findsNothing);
      expect(
        Theme.of(tester.element(find.text('API').first)).brightness,
        Brightness.dark,
      );
      await tapOn(find.text('Home'));

      await tapOn(find.text('Explore sample data'));
      await readAll();
      for (final tab in ['Links', 'Activity', 'Home']) {
        await tapOn(find.text(tab));
        await readAll();
      }

      // Logging out asks first.
      await tapOn(find.byTooltip('Settings'));
      await tapOn(find.text('Log out'));
      expect(find.text('Log out?'), findsOne);
      await tapOn(find.text('Cancel'));
      expect(find.text('Log out?'), findsNothing);
      expect(fake.paths, isNot(contains('logout')));
      await tapOn(find.text('Log out'));
      await tapOn(find.text('Log out').last);
      expect(fake.paths, contains('logout'));
      expect(find.text('Short links that are easy to share'), findsOne);
    });
  }
}
