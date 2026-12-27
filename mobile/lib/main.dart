import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'repo/api.dart';
import 'core/server.dart';
import 'repo/theme_store.dart';
import 'repo/token_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read first, or a dark app would start with a white flash.
  final theme = await ThemeStore().read();
  runApp(SnipApp(api: Api(server, SecureTokenStore()), theme: theme));
}
