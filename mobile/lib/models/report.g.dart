// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Count _$CountFromJson(Map<String, dynamic> json) =>
    _Count(name: json['name'] as String, count: (json['count'] as num).toInt());

Map<String, dynamic> _$CountToJson(_Count instance) => <String, dynamic>{
  'name': instance.name,
  'count': instance.count,
};

_Visit _$VisitFromJson(Map<String, dynamic> json) => _Visit(
  code: json['code'] as String,
  time: DateTime.parse(json['time'] as String),
  referrer: json['referrer'] as String? ?? '',
  source: json['source'] as String? ?? '',
  campaign: json['campaign'] as String? ?? '',
  device: json['device'] as String? ?? '',
  browser: json['browser'] as String? ?? '',
  os: json['os'] as String? ?? '',
  country: json['country'] as String? ?? '',
  region: json['region'] as String? ?? '',
  city: json['city'] as String? ?? '',
  automated: json['automated'] as bool? ?? false,
  ai: json['ai'] as String? ?? '',
);

Map<String, dynamic> _$VisitToJson(_Visit instance) => <String, dynamic>{
  'code': instance.code,
  'time': instance.time.toIso8601String(),
  'referrer': instance.referrer,
  'source': instance.source,
  'campaign': instance.campaign,
  'device': instance.device,
  'browser': instance.browser,
  'os': instance.os,
  'country': instance.country,
  'region': instance.region,
  'city': instance.city,
  'automated': instance.automated,
  'ai': instance.ai,
};

_Report _$ReportFromJson(Map<String, dynamic> json) => _Report(
  start: DateTime.parse(json['start'] as String),
  daily: (json['daily'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  total: (json['total'] as num).toInt(),
  previous: (json['previous'] as num).toInt(),
  breakdown: _readBreakdown(json['breakdown'] as Map<String, dynamic>?),
  recent:
      (json['recent'] as List<dynamic>?)
          ?.map((e) => Visit.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Visit>[],
);

Map<String, dynamic> _$ReportToJson(_Report instance) => <String, dynamic>{
  'start': instance.start.toIso8601String(),
  'daily': instance.daily,
  'total': instance.total,
  'previous': instance.previous,
  'breakdown': instance.breakdown.map(
    (k, e) => MapEntry(_$BreakdownKeyEnumMap[k]!, e),
  ),
  'recent': instance.recent,
};

const _$BreakdownKeyEnumMap = {
  BreakdownKey.links: 'links',
  BreakdownKey.referrers: 'referrers',
  BreakdownKey.sources: 'sources',
  BreakdownKey.campaigns: 'campaigns',
  BreakdownKey.devices: 'devices',
  BreakdownKey.browsers: 'browsers',
  BreakdownKey.systems: 'systems',
  BreakdownKey.countries: 'countries',
  BreakdownKey.regions: 'regions',
  BreakdownKey.cities: 'cities',
  BreakdownKey.traffic: 'traffic',
  BreakdownKey.assistants: 'assistants',
  BreakdownKey.aiBots: 'aiBots',
};
