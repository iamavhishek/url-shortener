import 'package:freezed_annotation/freezed_annotation.dart';

part 'link.freezed.dart';
part 'link.g.dart';

@freezed
abstract class Link with _$Link {
  const factory Link({
    required String code,
    required String url,
    required int clicks,
    DateTime? created,

    /// Clicks on each of the last 14 UTC days, oldest first.
    @Default(<int>[]) List<int> daily,

    /// Taken down for breaking the rules, so it opens a warning instead.
    @Default(false) bool blocked,

    /// Made up, for looking around.
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(false)
    bool sample,
  }) = _Link;

  factory Link.fromJson(Map<String, dynamic> json) => _$LinkFromJson(json);
}
