import 'package:freezed_annotation/freezed_annotation.dart';

import '../../models/account.dart';

part 'session_event.freezed.dart';

// Passwords must not end up in a log through toString().
@Freezed(toStringOverride: false)
sealed class SessionEvent with _$SessionEvent {
  /// Look for a saved session.
  const factory SessionEvent.started() = SessionStarted;
  const factory SessionEvent.logIn(String email, String password) =
      SessionLogIn;
  const factory SessionEvent.register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) = SessionRegister;
  const factory SessionEvent.logOut() = SessionLogOut;

  /// The profile or a switch was saved.
  const factory SessionEvent.accountChanged(Account account) =
      SessionAccountChanged;

  /// The server ended the session.
  const factory SessionEvent.expired() = SessionExpired;

  /// Forget the last error, before showing a form again.
  const factory SessionEvent.errorCleared() = SessionErrorCleared;
}
