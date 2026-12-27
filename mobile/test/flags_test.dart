import 'package:flutter_test/flutter_test.dart';
import 'package:snip/ui/flags.dart';

void main() {
  test('countries get their current flag', () {
    expect(flagFor('Nepal'), '🇳🇵');
    // These also have retired codes, which have no flag.
    expect(flagFor('Germany'), '🇩🇪');
    expect(flagFor('Vietnam'), '🇻🇳');
    expect(flagFor('United Kingdom'), '🇬🇧');
    expect(flagFor('Nowhere'), isNull);
  });
}
