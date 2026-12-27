import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:snip/core/setups.dart';

void main() {
  test('every setup names the server and has a place for the key', () {
    expect(setups, hasLength(15));
    for (final (:app, where: _, :code) in setups) {
      final text = code('https://snip.test/mcp');
      expect(text, contains('https://snip.test/mcp'), reason: app);
      expect(text, contains('Bearer YOUR_KEY'), reason: app);
      if (text.startsWith('{')) jsonDecode(text);
    }
  });
}
