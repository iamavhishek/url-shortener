import 'package:freezed_annotation/freezed_annotation.dart';

part 'report.freezed.dart';
part 'report.g.dart';

enum Days {
  week(7),
  month(30),
  quarter(90),
  all(null);

  const Days(this.count);

  final int? count;

  String get query => count?.toString() ?? 'all';
}

enum BreakdownKey {
  links,
  referrers,
  sources,
  campaigns,
  devices,
  browsers,
  systems,
  countries,
  regions,
  cities,
  traffic,

  /// People who came from an AI chat.
  assistants,

  /// Visits by the assistants' own bots.
  aiBots,
}

@freezed
abstract class Count with _$Count {
  const factory Count({required String name, required int count}) = _Count;

  factory Count.fromJson(Map<String, dynamic> json) => _$CountFromJson(json);
}

/// One click.
@freezed
abstract class Visit with _$Visit {
  const factory Visit({
    required String code,
    required DateTime time,
    @Default('') String referrer,
    @Default('') String source,
    @Default('') String campaign,
    @Default('') String device,
    @Default('') String browser,
    @Default('') String os,
    @Default('') String country,
    @Default('') String region,
    @Default('') String city,
    @Default(false) bool automated,

    /// The AI assistant that sent the visitor, or whose bot it was.
    @Default('') String ai,
  }) = _Visit;

  factory Visit.fromJson(Map<String, dynamic> json) => _$VisitFromJson(json);
}

@freezed
abstract class Report with _$Report {
  const factory Report({
    required DateTime start,
    required List<int> daily,
    required int total,
    required int previous,
    @JsonKey(fromJson: _readBreakdown)
    required Map<BreakdownKey, List<Count>> breakdown,
    @Default(<Visit>[]) List<Visit> recent,
  }) = _Report;

  factory Report.fromJson(Map<String, dynamic> json) => _$ReportFromJson(json);
}

/// Leaves out breakdowns that a newer server may add.
Map<BreakdownKey, List<Count>> _readBreakdown(Map<String, dynamic>? json) => {
  for (final key in BreakdownKey.values)
    if (json?.containsKey(key.name) ?? false)
      key: [
        for (final item in json![key.name] as List? ?? const [])
          Count.fromJson(item as Map<String, dynamic>),
      ],
};
