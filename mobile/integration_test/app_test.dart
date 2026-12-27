import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:snip/core/server.dart';
import 'package:snip/main.dart' as app;
import 'package:snip/repo/token_store.dart';

import 'helpers.dart';

/// A new person's whole way through the app, on a device and with a server that
/// may be filled with test data. See the README.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign up, shorten, get a click, read it, clean up', (
    tester,
  ) async {
    await SecureTokenStore().clear();
    final id = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final code = 'app-$id';
    await app.main();

    // A guest can shorten right away.
    await tester.type('Long URL', 'example.org/guest');
    await tester.tapOn(find.text('Shorten link'));
    await tester.waitFor(find.text('Your link is ready'));

    await tester.tapOn(find.text('Sign up'));
    await tester.type('First name', 'Asha');
    await tester.type('Last name', 'Rai');
    await tester.type('Email', 'app-$id@example.org');
    await tester.type('Password', 'test-password');
    await tester.tapOn(find.text('Create account').last);
    await tester.waitFor(find.text('Let’s get your first click'));

    await tester.tapOn(find.text('Create a link'));
    await tester.type('Long URL', 'https://example.org/spring');
    await tester.type('Custom alias', code);
    await tester.tapOn(find.text('Shorten link'));
    await tester.waitFor(find.text('Your link is ready'));

    // Someone clicks it.
    final client = HttpClient();
    final request = await client.getUrl(shortUrl(code))
      ..followRedirects = false;
    final response = await request.close();
    expect(response.statusCode, 302);
    client.close();

    await tester.tapOn(find.text('Home'));
    // Back to the top, then pull to refresh.
    await tester.waitFor(find.text('Share it'));
    await tester.fling(find.text('Share it'), const Offset(0, 400), 1200);
    await tester.waitFor(find.text('Your link is ready to share'));
    await tester.fling(
      find.text('Your link is ready to share'),
      const Offset(0, 400),
      1200,
    );
    await tester.waitFor(find.text('Latest clicks'));
    await tester.tapOn(find.text('/s/$code'));
    await tester.waitFor(find.text('Copy link'));
    await tester.waitFor(find.text('Clicks in the last 30 days'));

    await tester.tapOn(find.byTooltip('More actions'));
    await tester.tapOn(find.text('Delete link'));
    await tester.tapOn(find.text('Delete link').last);
    await tester.waitFor(find.text('Create a link'));

    await tester.tapOn(find.text('API'));
    await tester.tapOn(find.text('Create key'));
    await tester.type('Name', 'Test key');
    await tester.tapOn(find.text('Create key').last);
    await tester.waitFor(find.text('Copy your key'));
    await tester.tapOn(find.text('Done'));
    await tester.waitFor(find.text('Test key'));

    // Keys for AI assistants are separate.
    await tester.tapOn(find.text('MCP'));
    await tester.waitFor(find.text('Use Snip from your AI assistant'));
    expect(find.text('Test key'), findsNothing);

    await tester.tapOn(find.byTooltip('Settings'));
    await tester.type('Last name', 'Gurung');
    await tester.type('Phone', '+1 555 010 0199');
    await tester.tapOn(find.text('Save profile'));
    await tester.waitFor(find.text('Profile saved'));
    await tester.type('Current password', 'test-password');
    await tester.type('New password', 'other-password');
    await tester.tapOn(find.text('Change password'));
    await tester.waitFor(find.textContaining('Password changed'));
    await tester.tapOn(find.text('On').last);
    await tester.waitFor(find.text('Off'));
    await tester.tapOn(find.text('Dark'));
    await tester.tapOn(find.text('Back'));
    // Changing the password kept this session, and MCP left the bar.
    await tester.waitFor(find.text('Turn on MCP'));
    await tester.tapOn(find.text('API'));
    await tester.waitFor(find.text('Test key'));
    expect(find.text('MCP'), findsNothing);

    await tester.tapOn(find.byTooltip('Settings'));
    await tester.tapOn(find.text('System'));
    await tester.tapOn(find.text('Log out'));
    await tester.tapOn(find.text('Cancel'));
    await tester.tapOn(find.text('Log out'));
    await tester.waitFor(find.text('Log out?'));
    await tester.tapOn(find.text('Log out').last);
    await tester.waitFor(find.text('Short links that are easy to share'));
    expect(await SecureTokenStore().read(), isNull);
  });
}
