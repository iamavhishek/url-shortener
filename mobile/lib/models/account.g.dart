// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Account _$AccountFromJson(Map<String, dynamic> json) => _Account(
  id: (json['id'] as num?)?.toInt() ?? 0,
  email: json['email'] as String,
  firstName: json['firstName'] as String? ?? '',
  lastName: json['lastName'] as String? ?? '',
  phone: json['phone'] as String? ?? '',
  apiEnabled: json['apiEnabled'] as bool? ?? true,
  mcpEnabled: json['mcpEnabled'] as bool? ?? true,
);

Map<String, dynamic> _$AccountToJson(_Account instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'phone': instance.phone,
  'apiEnabled': instance.apiEnabled,
  'mcpEnabled': instance.mcpEnabled,
};
