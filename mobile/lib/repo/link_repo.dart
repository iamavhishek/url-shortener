import '../models/link.dart';
import '../models/report.dart';
import 'api.dart';

class LinkRepo {
  const LinkRepo(this._api);

  final Api _api;

  Future<List<Link>> list() async => [
    for (final item in await _api.request('GET', 'links') as List)
      Link.fromJson(item as Map<String, dynamic>),
  ];

  Future<Link> create(String url, String alias) async => Link.fromJson(
    await _api.request('POST', 'links', body: {'url': url, 'alias': alias})
        as Map<String, dynamic>,
  );

  Future<void> delete(String code) => _api.request('DELETE', 'links/$code');

  /// The report for one link, or for all of them when [code] is empty.
  Future<Report> report(
    String code,
    Days days, {
    required bool excludeBots,
  }) async => Report.fromJson(
    await _api.request(
      'GET',
      'analytics',
      query: {'code': code, 'days': days.query, 'excludeBots': excludeBots},
    ) as Map<String, dynamic>,
  );
}
