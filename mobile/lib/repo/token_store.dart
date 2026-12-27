import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the refresh token between app starts.
abstract interface class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

/// The iOS Keychain or the Android Keystore.
class SecureTokenStore implements TokenStore {
  static const _key = 'refresh';
  static const _installed = 'installed';
  final _storage = const FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @override
  Future<String?> read() async {
    // iOS keeps the Keychain when an app is deleted. A new install must not
    // sign in to the account of whoever had the app before.
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_installed) != true) {
      await _storage.delete(key: _key);
      await prefs.setBool(_installed, true);
      return null;
    }
    return _storage.read(key: _key);
  }

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
