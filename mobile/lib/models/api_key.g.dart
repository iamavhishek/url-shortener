// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_key.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApiKey _$ApiKeyFromJson(Map<String, dynamic> json) => _ApiKey(
  id: (json['id'] as num).toInt(),
  kind: $enumDecodeNullable(_$KeyKindEnumMap, json['kind']) ?? KeyKind.api,
  name: json['name'] as String,
  prefix: json['prefix'] as String,
  access: $enumDecodeNullable(_$AccessEnumMap, json['access']) ?? Access.full,
  created: DateTime.parse(json['created'] as String),
  lastUsed: json['lastUsed'] == null
      ? null
      : DateTime.parse(json['lastUsed'] as String),
);

Map<String, dynamic> _$ApiKeyToJson(_ApiKey instance) => <String, dynamic>{
  'id': instance.id,
  'kind': _$KeyKindEnumMap[instance.kind]!,
  'name': instance.name,
  'prefix': instance.prefix,
  'access': _$AccessEnumMap[instance.access]!,
  'created': instance.created.toIso8601String(),
  'lastUsed': instance.lastUsed?.toIso8601String(),
};

const _$KeyKindEnumMap = {KeyKind.api: 'api', KeyKind.mcp: 'mcp'};

const _$AccessEnumMap = {
  Access.readCreate: 'read_create',
  Access.read: 'read',
  Access.create: 'create',
  Access.full: 'full',
};
