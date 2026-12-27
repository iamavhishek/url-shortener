import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/report.dart';
import '../../repo/api.dart';
import '../../repo/link_repo.dart';
import '../../repo/visit_store.dart';
import '../report/report_bloc.dart';
import '../visit.dart';
import 'links_event.dart';
import 'links_state.dart';

/// The links of the account, or of a guest until the app closes.
class LinksBloc extends Bloc<LinksEvent, LinksState> {
  LinksBloc(LinkRepo repo, VisitStore visits)
    : this._(repo, visits, const LinksState());

  LinksBloc.guest(LinkRepo repo)
    : this._(repo, null, const LinksState(owned: []));

  LinksBloc._(this._repo, this._visits, super.initialState) {
    on<LinksLoad>(_onLoad, transformer: droppable());
    on<LinksCreate>(_onCreate, transformer: droppable());
    on<LinksCleared>(
      (event, emit) => emit(
        state.copyWith(created: null, createError: null, deleteError: null),
      ),
    );
    on<LinksDelete>(_onDelete, transformer: droppable());
    on<LinksDemo>((event, emit) => emit(state.copyWith(demo: event.on)));
  }

  final LinkRepo _repo;
  final VisitStore? _visits;

  /// A report about these links: sample data while looking around.
  ReportBloc report({String code = '', Days days = Days.month}) =>
      ReportBloc(state.demo ? null : _repo, code: code, days: days);

  /// Loads again and completes when that is done, for pull to refresh.
  Future<void> reload() async {
    final done = stream.firstWhere(
      (state) => !state.loading,
      orElse: () => state,
    );
    add(const LinksEvent.load());
    await done;
  }

  Future<void> _onLoad(LinksLoad event, Emitter<LinksState> emit) async {
    emit(state.copyWith(loading: true));
    try {
      final links = await _repo.list();
      final (:record, :news) = nextVisit(
        await _visits?.read(),
        links,
        DateTime.now().toUtc(),
      );
      if (emit.isDone) return;
      await _visits?.save(record);
      emit(
        state.copyWith(loading: false, owned: links, news: news, error: null),
      );
    } on ApiException catch (error) {
      emit(state.copyWith(loading: false, error: error.message));
    }
  }

  Future<void> _onCreate(LinksCreate event, Emitter<LinksState> emit) async {
    emit(state.copyWith(creating: true, created: null, createError: null));
    try {
      final link = await _repo.create(event.url, event.alias);
      emit(
        state.copyWith(
          creating: false,
          created: link,
          owned: [link, ...?state.owned?.where((old) => old.code != link.code)],
        ),
      );
      final stored = await _visits?.read();
      if (stored != null && !emit.isDone) {
        await _visits?.save(withNewLink(stored, link.code));
      }
    } on ApiException catch (error) {
      emit(state.copyWith(creating: false, createError: error.message));
    }
  }

  Future<void> _onDelete(LinksDelete event, Emitter<LinksState> emit) async {
    emit(state.copyWith(deleting: event.code, deleteError: null));
    try {
      await _repo.delete(event.code);
      emit(
        state.copyWith(
          deleting: null,
          created: state.created?.code == event.code ? null : state.created,
          owned: [...?state.owned?.where((link) => link.code != event.code)],
        ),
      );
    } on ApiException catch (error) {
      emit(state.copyWith(deleting: null, deleteError: error.message));
    }
  }
}
