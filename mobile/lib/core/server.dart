import 'package:flutter/foundation.dart';

const _defined = String.fromEnvironment('SNIP_SERVER');

/// Where Snip runs. Set it with `--dart-define=SNIP_SERVER=https://…`.
/// Without it, the app looks for the server on the computer it is developed on,
/// which an Android emulator reaches at 10.0.2.2.
final Uri server = Uri.parse(
  _defined.isNotEmpty
      ? _defined
      : defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8080'
      : 'http://127.0.0.1:8080',
);

/// The address people click.
Uri shortUrl(String code) => server.replace(path: '/s/$code');

/// The same address as shown on screen, without `https://`.
String shortLabel(String code) => '${server.authority}/s/$code';

/// True when only this computer can open the short links.
bool get isLocalServer =>
    const {'localhost', '127.0.0.1', '10.0.2.2', '::1'}.contains(server.host);
