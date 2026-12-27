import 'package:freezed_annotation/freezed_annotation.dart';

import '../../models/link.dart';
import '../../models/visit_record.dart';
import '../../repo/sample_data.dart';

part 'links_state.freezed.dart';

@freezed
abstract class LinksState with _$LinksState {
  const LinksState._();

  const factory LinksState({
    /// Null until the first answer arrives.
    List<Link>? owned,
    News? news,
    @Default(false) bool loading,
    String? error,

    /// Looking around with sample data.
    @Default(false) bool demo,

    @Default(false) bool creating,
    Link? created,
    String? createError,

    /// The link being deleted.
    String? deleting,
    String? deleteError,
  }) = _LinksState;

  List<Link>? get links => demo ? demoLinks : owned;

  int get lifetime => (links ?? []).fold(0, (sum, link) => sum + link.clicks);

  Link? find(String code) =>
      links?.where((link) => link.code == code).firstOrNull;
}
