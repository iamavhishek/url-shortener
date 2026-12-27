import 'package:freezed_annotation/freezed_annotation.dart';

import '../../models/report.dart';

part 'report_event.freezed.dart';

/// Asks for a report. What is left out stays as it was.
@freezed
sealed class ReportEvent with _$ReportEvent {
  const factory ReportEvent.load({
    String? code,
    Days? days,
    bool? excludeBots,
  }) = ReportLoad;
}
