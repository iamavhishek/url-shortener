import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_state.freezed.dart';

enum SettingsPart { profile, password, access }

@freezed
abstract class SettingsState with _$SettingsState {
  const factory SettingsState({
    @Default(false) bool busy,

    /// What is being saved, or was saved last.
    SettingsPart? part,
    String? error,
  }) = _SettingsState;

  const SettingsState._();

  bool saving(SettingsPart which) => busy && part == which;
  bool saved(SettingsPart which) => !busy && part == which && error == null;
  String? errorOf(SettingsPart which) => part == which ? error : null;
}
