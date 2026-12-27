import 'package:freezed_annotation/freezed_annotation.dart';

import '../../models/api_key.dart';

part 'settings_event.freezed.dart';

// Passwords must not end up in a log through toString().
@Freezed(toStringOverride: false)
sealed class SettingsEvent with _$SettingsEvent {
  const factory SettingsEvent.profile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,

    /// The current one, needed only for a new email.
    required String password,
  }) = SettingsProfile;
  const factory SettingsEvent.password(String current, String next) =
      SettingsPassword;

  /// Turn the API or MCP on or off.
  const factory SettingsEvent.enable(KeyKind kind, bool on) = SettingsEnable;

  /// Forget how the last save went.
  const factory SettingsEvent.cleared() = SettingsCleared;
}
