import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

extension Steps on WidgetTester {
  /// Waits for the server and for animations. pumpAndSettle would never end
  /// while a loading shimmer runs.
  Future<void> waitFor(Finder finder) async {
    for (var i = 0; i < 100; i++) {
      await pump(const Duration(milliseconds: 100));
      if (finder.evaluate().isNotEmpty) {
        // Lets the panel or page finish moving.
        for (var j = 0; j < 6; j++) {
          await pump(const Duration(milliseconds: 100));
        }
        return;
      }
    }
    final texts = [
      for (final text in widgetList<Text>(find.byType(Text))) ?text.data,
    ];
    fail('Never appeared: $finder. On screen: $texts');
  }

  Future<void> tapOn(Finder finder) async {
    await waitFor(finder);
    await ensureVisible(finder.first);
    await pump(const Duration(milliseconds: 200));
    await tap(finder.first);
    await pump(const Duration(milliseconds: 100));
  }

  Future<void> type(String label, String text) async {
    final field = find.descendant(
      of: find.bySemanticsLabel(RegExp('^$label')),
      matching: find.byType(EditableText),
    );
    await waitFor(field);
    await enterText(field.first, text);
    await pump(const Duration(milliseconds: 100));
  }
}
