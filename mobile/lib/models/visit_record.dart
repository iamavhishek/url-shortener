import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'visit_record.freezed.dart';
part 'visit_record.g.dart';

/// The click counts seen on this visit and the one before.
@freezed
abstract class VisitRecord with _$VisitRecord {
  const VisitRecord._();

  const factory VisitRecord({
    required DateTime at,
    required Map<String, int> baseline,

    /// Null until there was an earlier visit to compare with.
    DateTime? baselineAt,
    required Map<String, int> latest,
  }) = _VisitRecord;

  factory VisitRecord.fromJson(Map<String, dynamic> json) =>
      _$VisitRecordFromJson(json);

  /// Null when the stored text is damaged.
  static VisitRecord? tryParse(String raw) {
    try {
      return VisitRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

/// What happened since the last visit.
@freezed
abstract class News with _$News {
  const factory News({
    required DateTime since,
    required int clicks,
    ({String code, int clicks})? top,
  }) = _News;
}
