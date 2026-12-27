/// Accepts what people type, such as "example.com/page". Null when it can't be a web address.
String? webAddress(String input) {
  final text = input.trim();
  if (RegExp(r'^https?://', caseSensitive: false).hasMatch(text)) {
    return _canParse(text) ? text : null;
  }
  final guess = 'https://$text';
  if (RegExp(r'\s').hasMatch(text) || !_canParse(guess)) return null;
  final uri = Uri.parse(guess);
  // A lone word or an email address is more likely a mistake than a site.
  return RegExp(r'\.[^.]').hasMatch(uri.host) && uri.userInfo.isEmpty
      ? guess
      : null;
}

bool _canParse(String text) {
  final uri = Uri.tryParse(text);
  if (uri == null) return false;
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return false;
  return uri.host.isNotEmpty;
}
