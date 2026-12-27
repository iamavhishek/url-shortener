import 'package:freezed_annotation/freezed_annotation.dart';

import '../../models/report.dart';

part 'report_state.freezed.dart';

@freezed
abstract class ReportState with _$ReportState {
  const factory ReportState({
    /// The link the report is about. Empty means all of them.
    @Default('') String code,

    /// What was asked for.
    @Default(Days.month) Days days,
    @Default(false) bool excludeBots,

    /// The last answer, and the range it covers. It stays up while the next one
    /// loads, so labels always match the numbers.
    Report? report,
    @Default(Days.month) Days covered,
    String? error,
  }) = _ReportState;
}
