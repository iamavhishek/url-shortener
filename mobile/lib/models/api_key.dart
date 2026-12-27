import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_key.freezed.dart';
part 'api_key.g.dart';

/// What a key may do.
@JsonEnum(valueField: 'code')
enum Access {
  readCreate('read_create'),
  read('read'),
  create('create'),
  full('full');

  const Access(this.code);

  final String code;
}

/// Where a key works: the API, or AI assistants through MCP.
enum KeyKind {
  api('API'),
  mcp('MCP');

  const KeyKind(this.label);

  final String label;
}

@freezed
abstract class ApiKey with _$ApiKey {
  const factory ApiKey({
    required int id,
    @Default(KeyKind.api) KeyKind kind,
    required String name,

    /// The start of the key. The rest can't be shown again.
    required String prefix,
    @Default(Access.full) Access access,
    required DateTime created,
    DateTime? lastUsed,
  }) = _ApiKey;

  factory ApiKey.fromJson(Map<String, dynamic> json) => _$ApiKeyFromJson(json);
}
