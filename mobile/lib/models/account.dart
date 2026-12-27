import 'package:freezed_annotation/freezed_annotation.dart';

import 'api_key.dart';

part 'account.freezed.dart';
part 'account.g.dart';

/// Who is signed in, and what is turned on for them.
@freezed
abstract class Account with _$Account {
  const factory Account({
    /// Stays the same when the email changes.
    @Default(0) int id,
    required String email,

    /// Empty for accounts made before sign-up asked for a name.
    @Default('') String firstName,
    @Default('') String lastName,
    @Default('') String phone,
    @Default(true) bool apiEnabled,
    @Default(true) bool mcpEnabled,
  }) = _Account;

  const Account._();

  factory Account.fromJson(Map<String, dynamic> json) =>
      _$AccountFromJson(json);

  String get name => '$firstName $lastName'.trim();

  /// Whether the API or MCP is turned on.
  bool has(KeyKind kind) => switch (kind) {
    KeyKind.api => apiEnabled,
    KeyKind.mcp => mcpEnabled,
  };
}
