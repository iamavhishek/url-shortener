import 'package:freezed_annotation/freezed_annotation.dart';

import '../../models/api_key.dart';

part 'keys_event.freezed.dart';

@freezed
sealed class KeysEvent with _$KeysEvent {
  const factory KeysEvent.load() = KeysLoad;
  const factory KeysEvent.create(KeyKind kind, String name, Access access) =
      KeysCreate;
  const factory KeysEvent.delete(int id) = KeysDelete;

  /// Forget the new key or the last error, before or after showing a form.
  const factory KeysEvent.cleared() = KeysCleared;
}
