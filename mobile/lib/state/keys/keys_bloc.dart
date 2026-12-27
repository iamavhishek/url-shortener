import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repo/api.dart';
import '../../repo/key_repo.dart';
import 'keys_event.dart';
import 'keys_state.dart';

class KeysBloc extends Bloc<KeysEvent, KeysState> {
  KeysBloc(this._repo) : super(const KeysState()) {
    on<KeysLoad>(_onLoad, transformer: droppable());
    on<KeysCreate>(_onCreate, transformer: droppable());
    on<KeysDelete>(_onDelete, transformer: droppable());
    on<KeysCleared>(
      (event, emit) => emit(state.copyWith(secret: null, changeError: null)),
    );
  }

  final KeyRepo _repo;

  /// Loads again and completes when that is done, for pull to refresh.
  Future<void> reload() async {
    final done = stream.firstWhere(
      (state) => !state.loading,
      orElse: () => state,
    );
    add(const KeysEvent.load());
    await done;
  }

  Future<void> _onLoad(KeysLoad event, Emitter<KeysState> emit) async {
    emit(state.copyWith(loading: true));
    try {
      final keys = await _repo.list();
      emit(state.copyWith(loading: false, keys: keys, error: null));
    } on ApiException catch (error) {
      emit(state.copyWith(loading: false, error: error.message));
    }
  }

  Future<void> _onCreate(KeysCreate event, Emitter<KeysState> emit) async {
    emit(state.copyWith(busy: true, changeError: null));
    try {
      final (:item, :secret) = await _repo.create(
        event.kind,
        event.name,
        event.access,
      );
      emit(
        state.copyWith(
          busy: false,
          secret: secret,
          keys: [item, ...?state.keys],
        ),
      );
    } on ApiException catch (error) {
      emit(state.copyWith(busy: false, changeError: error.message));
    }
  }

  Future<void> _onDelete(KeysDelete event, Emitter<KeysState> emit) async {
    emit(state.copyWith(busy: true, changeError: null));
    try {
      await _repo.delete(event.id);
      emit(
        state.copyWith(
          busy: false,
          keys: [...?state.keys?.where((key) => key.id != event.id)],
        ),
      );
    } on ApiException catch (error) {
      emit(state.copyWith(busy: false, changeError: error.message));
    }
  }
}
