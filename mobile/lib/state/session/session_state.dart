import 'package:freezed_annotation/freezed_annotation.dart';

import '../../models/account.dart';

part 'session_state.freezed.dart';

enum SessionStatus {
  /// Looking for a saved session.
  starting,

  /// There is a saved session, but the server can't be reached to check it.
  offline,
  guest,
  signedIn,
}

@freezed
abstract class SessionState with _$SessionState {
  const factory SessionState({
    @Default(SessionStatus.starting) SessionStatus status,

    /// Set while signed in.
    Account? account,

    /// Signed out by the server rather than by the person.
    @Default(false) bool expired,

    /// Logging in or out.
    @Default(false) bool busy,
    String? error,
  }) = _SessionState;
}
