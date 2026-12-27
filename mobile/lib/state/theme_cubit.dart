import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../repo/theme_store.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._store, super.initialState);

  final ThemeStore _store;

  Future<void> choose(ThemeMode mode) {
    emit(mode);
    return _store.save(mode);
  }
}
