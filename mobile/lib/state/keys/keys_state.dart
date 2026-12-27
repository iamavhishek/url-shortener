import 'package:freezed_annotation/freezed_annotation.dart';

import '../../models/api_key.dart';

part 'keys_state.freezed.dart';

// The secret must not end up in a log through toString().
@Freezed(toStringOverride: false)
abstract class KeysState with _$KeysState {
  const factory KeysState({
    /// Null until the first answer arrives.
    List<ApiKey>? keys,
    @Default(false) bool loading,
    String? error,

    /// Creating or deleting a key.
    @Default(false) bool busy,
    String? changeError,

    /// The full new key, which is shown only once.
    String? secret,
  }) = _KeysState;
}
