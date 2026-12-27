import '../models/api_key.dart';
import 'api.dart';

class KeyRepo {
  const KeyRepo(this._api);

  final Api _api;

  Future<List<ApiKey>> list() async => [
    for (final item in await _api.request('GET', 'keys') as List)
      ApiKey.fromJson(item as Map<String, dynamic>),
  ];

  /// The full key comes back only this once.
  Future<({ApiKey item, String secret})> create(
    KeyKind kind,
    String name,
    Access access,
  ) async {
    final data = await _api.request(
      'POST',
      'keys',
      body: {'kind': kind.name, 'name': name, 'access': access.code},
    ) as Map<String, dynamic>;
    return (item: ApiKey.fromJson(data), secret: data['key'] as String);
  }

  Future<void> delete(int id) => _api.request('DELETE', 'keys/$id');
}
