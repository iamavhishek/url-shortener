import 'package:freezed_annotation/freezed_annotation.dart';

part 'links_event.freezed.dart';

@freezed
sealed class LinksEvent with _$LinksEvent {
  const factory LinksEvent.load() = LinksLoad;
  const factory LinksEvent.create(String url, String alias) = LinksCreate;

  /// Forget the last new link and the last errors.
  const factory LinksEvent.cleared() = LinksCleared;
  const factory LinksEvent.delete(String code) = LinksDelete;

  /// Look around with sample data, or stop.
  const factory LinksEvent.demo(bool on) = LinksDemo;
}
