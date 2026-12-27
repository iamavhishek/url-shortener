import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/account.dart';
import '../../repo/account_repo.dart';
import '../../repo/api.dart';
import 'settings_event.dart';
import 'settings_state.dart';

/// Saves one change to the account at a time.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._repo, {required this.onAccount})
    : super(const SettingsState()) {
    on<SettingsEvent>(_onEvent, transformer: droppable());
  }

  final AccountRepo _repo;

  /// Receives the account as the server saved it.
  final void Function(Account account) onAccount;

  Future<void> _onEvent(SettingsEvent event, Emitter<SettingsState> emit) =>
      switch (event) {
        SettingsProfile() => _save(
          SettingsPart.profile,
          emit,
          () async => onAccount(
            await _repo.saveProfile(
              firstName: event.firstName,
              lastName: event.lastName,
              email: event.email,
              phone: event.phone,
              password: event.password,
            ),
          ),
        ),
        SettingsPassword() => _save(
          SettingsPart.password,
          emit,
          () => _repo.changePassword(event.current, event.next),
        ),
        SettingsEnable() => _save(
          SettingsPart.access,
          emit,
          () async => onAccount(await _repo.setEnabled(event.kind, event.on)),
        ),
        SettingsCleared() => Future.sync(() => emit(const SettingsState())),
      };

  Future<void> _save(
    SettingsPart part,
    Emitter<SettingsState> emit,
    Future<void> Function() action,
  ) async {
    emit(SettingsState(busy: true, part: part));
    try {
      await action();
      emit(SettingsState(part: part));
    } on ApiException catch (error) {
      emit(SettingsState(part: part, error: error.message));
    }
  }
}
