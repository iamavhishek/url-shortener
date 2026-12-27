import 'package:flutter_test/flutter_test.dart';
import 'package:snip/core/address.dart';

void main() {
  test('addresses without https:// get it', () {
    expect(webAddress('example.com'), 'https://example.com');
    expect(
      webAddress(' www.example.com/a?b=c '),
      'https://www.example.com/a?b=c',
    );
    expect(webAddress('example.com:8080/a'), 'https://example.com:8080/a');
  });

  test('full addresses stay as typed', () {
    for (final url in [
      'https://example.com/a',
      'http://localhost:3000',
      'HTTP://intranet/x',
    ]) {
      expect(webAddress(url), url, reason: url);
    }
  });

  test('anything else is refused', () {
    for (final text in [
      '',
      'hello',
      'two words.com',
      'https://',
      'javascript:alert(1)',
      'mailto:a@example.com',
      'a@example.com',
      'ftp://example.com',
    ]) {
      expect(webAddress(text), isNull, reason: text);
    }
  });
}
