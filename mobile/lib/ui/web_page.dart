import 'package:url_launcher/url_launcher.dart';

import '../core/server.dart';

/// Opens a page of the website that the app doesn't have.
Future<void> openWebPage(String path) =>
    launchUrl(server.replace(path: path), mode: LaunchMode.externalApplication);
