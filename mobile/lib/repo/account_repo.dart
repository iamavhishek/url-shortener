import '../models/account.dart';
import '../models/api_key.dart';
import 'api.dart';

class AccountRepo {
  const AccountRepo(this._api);

  final Api _api;

  /// A new email also needs the [password].
  Future<Account> saveProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) => _account('account', {
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phone': phone,
    'password': password,
  });

  /// Signs out every other device.
  Future<void> changePassword(String current, String password) => _api.request(
    'PUT',
    'account/password',
    body: {'current': current, 'password': password},
    // Tells the server which session to keep.
    identify: true,
  );

  /// Turns the API or MCP on or off for the whole account.
  Future<Account> setEnabled(KeyKind kind, bool on) =>
      _account('account/access', {kind.name: on});

  Future<Account> _account(String path, Map<String, Object> body) async =>
      Account.fromJson(
        await _api.request('PUT', path, body: body) as Map<String, dynamic>,
      );
}
