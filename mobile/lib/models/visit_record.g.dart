// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visit_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VisitRecord _$VisitRecordFromJson(Map<String, dynamic> json) => _VisitRecord(
  at: DateTime.parse(json['at'] as String),
  baseline: Map<String, int>.from(json['baseline'] as Map),
  baselineAt: json['baselineAt'] == null
      ? null
      : DateTime.parse(json['baselineAt'] as String),
  latest: Map<String, int>.from(json['latest'] as Map),
);

Map<String, dynamic> _$VisitRecordToJson(_VisitRecord instance) =>
    <String, dynamic>{
      'at': instance.at.toIso8601String(),
      'baseline': instance.baseline,
      'baselineAt': instance.baselineAt?.toIso8601String(),
      'latest': instance.latest,
    };
