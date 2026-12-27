import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repo/api.dart';
import 'session_event.dart';
import 'session_state.dart';

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc(this._api) : super(const SessionState()) {
    on<SessionStarted>(_onStarted, transformer: droppable());
    on<SessionLogIn>(
      (event, emit) => _enter('login', {
        'email': event.email,
        'password': event.password,
      }, emit),
      transformer: droppable(),
    );
    on<SessionRegister>(
      (event, emit) => _enter('register', {
        'firstName': event.firstName,
        'lastName': event.lastName,
        'email': event.email,
        'phone': event.phone,
        'password': event.password,
      }, emit),
      transformer: droppable(),
    );
    on<SessionLogOut>(_onLogOut, transformer: droppable());
    on<SessionAccountChanged>((event, emit) {
      // An answer can arrive after logging out.
      if (state.status == SessionStatus.signedIn) {
        emit(state.copyWith(account: event.account));
      }
    });
    on<SessionExpired>((event, emit) {
      // At the start, _onStarted decides.
      if (state.status == SessionStatus.signedIn) {
        emit(const SessionState(status: SessionStatus.guest, expired: true));
      }
    });
    on<SessionErrorCleared>((event, emit) => emit(state.copyWith(error: null)));
    _expired = _api.expired.listen((_) => add(const SessionEvent.expired()));
  }

  final Api _api;
  late final StreamSubscription<void> _expired;

  Future<void> _onStarted(
    SessionStarted event,
    Emitter<SessionState> emit,
  ) async {
    emit(const SessionState());
    try {
      final account = await _api.restore();
      emit(
        account == null
            ? const SessionState(status: SessionStatus.guest)
            : SessionState(status: SessionStatus.signedIn, account: account),
      );
    } on ApiException catch (error) {
      emit(SessionState(status: SessionStatus.offline, error: error.message));
    }
  }

  Future<void> _enter(
    String mode,
    Map<String, String> form,
    Emitter<SessionState> emit,
  ) async {
    emit(state.copyWith(busy: true, error: null));
    try {
      final account = await _api.signIn(mode, form);
      emit(SessionState(status: SessionStatus.signedIn, account: account));
    } on ApiException catch (error) {
      emit(state.copyWith(busy: false, error: error.message));
    }
  }

  Future<void> _onLogOut(
    SessionLogOut event,
    Emitter<SessionState> emit,
  ) async {
    emit(state.copyWith(busy: true, error: null));
    try {
      await _api.signOut();
      emit(const SessionState(status: SessionStatus.guest));
    } on ApiException catch (error) {
      emit(state.copyWith(busy: false, error: error.message));
    }
  }

  @override
  Future<void> close() {
    _expired.cancel();
    return super.close();
  }
}
