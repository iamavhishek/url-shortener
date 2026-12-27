import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The same rule as in the web app: ui -> state -> repo.
void main() {
  test('layers only depend in one direction', () {
    const banned = {
      'core': ['repo', 'state', 'ui'],
      'models': ['core', 'repo', 'state', 'ui'],
      'repo': ['state', 'ui'],
      'state': ['ui'],
      'ui': ['repo'],
    };
    final violations = <String>[];
    var files = 0;
    for (final MapEntry(key: layer, value: others) in banned.entries) {
      for (final file in Directory('lib/$layer').listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        files++;
        for (final import in RegExp(
          r'''^(?:import|export|part) ['"]([^'"]+)['"]''',
          multiLine: true,
        ).allMatches(file.readAsStringSync())) {
          final target = file.uri.resolve(import[1]!).path;
          for (final other in others) {
            if (target.contains('lib/$other/')) {
              violations.add('${file.path} imports ${import[1]}');
            }
          }
        }
      }
    }
    expect(files, greaterThan(40));
    expect(violations, isEmpty);
  });
}
