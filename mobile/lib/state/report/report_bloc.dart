import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/report.dart';
import '../../repo/api.dart';
import '../../repo/link_repo.dart';
import '../../repo/sample_data.dart';
import 'report_event.dart';
import 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  /// Without a [_repo], reports are made from sample data.
  ReportBloc(this._repo, {String code = '', Days days = Days.month})
    : super(ReportState(code: code, days: days, covered: days)) {
    // A newer question makes the answer to the last one worthless.
    on<ReportLoad>(_onLoad, transformer: restartable());
  }

  final LinkRepo? _repo;

  bool get sample => _repo == null;

  Future<void> _onLoad(ReportLoad event, Emitter<ReportState> emit) async {
    final code = event.code ?? state.code;
    final days = event.days ?? state.days;
    final excludeBots = event.excludeBots ?? state.excludeBots;
    emit(
      state.copyWith(
        code: code,
        days: days,
        excludeBots: excludeBots,
        report: code == state.code ? state.report : null,
        error: null,
      ),
    );
    try {
      final report =
          await _repo?.report(code, days, excludeBots: excludeBots) ??
          sampleReport(code, days, excludeBots: excludeBots);
      emit(state.copyWith(report: report, covered: days));
    } on ApiException catch (error) {
      emit(state.copyWith(error: error.message));
    }
  }
}
