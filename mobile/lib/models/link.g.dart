// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Link _$LinkFromJson(Map<String, dynamic> json) => _Link(
  code: json['code'] as String,
  url: json['url'] as String,
  clicks: (json['clicks'] as num).toInt(),
  created: json['created'] == null
      ? null
      : DateTime.parse(json['created'] as String),
  daily:
      (json['daily'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
  blocked: json['blocked'] as bool? ?? false,
);

Map<String, dynamic> _$LinkToJson(_Link instance) => <String, dynamic>{
  'code': instance.code,
  'url': instance.url,
  'clicks': instance.clicks,
  'created': instance.created?.toIso8601String(),
  'daily': instance.daily,
  'blocked': instance.blocked,
};
