// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Count {

 String get name; int get count;
/// Create a copy of Count
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountCopyWith<Count> get copyWith => _$CountCopyWithImpl<Count>(this as Count, _$identity);

  /// Serializes this Count to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Count;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Count&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Count;
  return Object.hash(runtimeType,_this.name,_this.count);
}

@override
String toString() {
  final _this = this as Count;
  return 'Count(name: ${_this.name}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $CountCopyWith<$Res>  {
  factory $CountCopyWith(Count value, $Res Function(Count) _then) = _$CountCopyWithImpl;
@useResult
$Res call({
 String name, int count
});




}
/// @nodoc
class _$CountCopyWithImpl<$Res>
    implements $CountCopyWith<$Res> {
  _$CountCopyWithImpl(this._self, this._then);

  final Count _self;
  final $Res Function(Count) _then;

/// Create a copy of Count
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? count = null,}) {
  return _then(Count(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Count].
extension CountPatterns on Count {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Count value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Count() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Count value)  $default,){
final _that = this;
switch (_that) {
case _Count():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Count value)?  $default,){
final _that = this;
switch (_that) {
case _Count() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Count() when $default != null:
return $default(_that.name,_that.count);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int count)  $default,) {final _that = this;
switch (_that) {
case _Count():
return $default(_that.name,_that.count);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int count)?  $default,) {final _that = this;
switch (_that) {
case _Count() when $default != null:
return $default(_that.name,_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Count implements Count {
  const _Count({required this.name, required this.count});
  factory _Count.fromJson(Map<String, dynamic> json) => _$CountFromJson(json);

@override final  String name;
@override final  int count;

/// Create a copy of Count
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CountCopyWith<_Count> get copyWith => __$CountCopyWithImpl<_Count>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Count&&(identical(other.name, name) || other.name == name)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,count);
}

@override
String toString() {
    return 'Count(name: $name, count: $count)';
}


}

/// @nodoc
abstract mixin class _$CountCopyWith<$Res> implements $CountCopyWith<$Res> {
  factory _$CountCopyWith(_Count value, $Res Function(_Count) _then) = __$CountCopyWithImpl;
@override @useResult
$Res call({
 String name, int count
});




}
/// @nodoc
class __$CountCopyWithImpl<$Res>
    implements _$CountCopyWith<$Res> {
  __$CountCopyWithImpl(this._self, this._then);

  final _Count _self;
  final $Res Function(_Count) _then;

/// Create a copy of Count
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? count = null,}) {
  return _then(_Count(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Visit {

 String get code; DateTime get time; String get referrer; String get source; String get campaign; String get device; String get browser; String get os; String get country; String get region; String get city; bool get automated;/// The AI assistant that sent the visitor, or whose bot it was.
 String get ai;
/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VisitCopyWith<Visit> get copyWith => _$VisitCopyWithImpl<Visit>(this as Visit, _$identity);

  /// Serializes this Visit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Visit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Visit&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.referrer, _this.referrer) || other.referrer == _this.referrer)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.campaign, _this.campaign) || other.campaign == _this.campaign)&&(identical(other.device, _this.device) || other.device == _this.device)&&(identical(other.browser, _this.browser) || other.browser == _this.browser)&&(identical(other.os, _this.os) || other.os == _this.os)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.automated, _this.automated) || other.automated == _this.automated)&&(identical(other.ai, _this.ai) || other.ai == _this.ai));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Visit;
  return Object.hash(runtimeType,_this.code,_this.time,_this.referrer,_this.source,_this.campaign,_this.device,_this.browser,_this.os,_this.country,_this.region,_this.city,_this.automated,_this.ai);
}

@override
String toString() {
  final _this = this as Visit;
  return 'Visit(code: ${_this.code}, time: ${_this.time}, referrer: ${_this.referrer}, source: ${_this.source}, campaign: ${_this.campaign}, device: ${_this.device}, browser: ${_this.browser}, os: ${_this.os}, country: ${_this.country}, region: ${_this.region}, city: ${_this.city}, automated: ${_this.automated}, ai: ${_this.ai})';
}


}

/// @nodoc
abstract mixin class $VisitCopyWith<$Res>  {
  factory $VisitCopyWith(Visit value, $Res Function(Visit) _then) = _$VisitCopyWithImpl;
@useResult
$Res call({
 String code, DateTime time, String referrer, String source, String campaign, String device, String browser, String os, String country, String region, String city, bool automated, String ai
});




}
/// @nodoc
class _$VisitCopyWithImpl<$Res>
    implements $VisitCopyWith<$Res> {
  _$VisitCopyWithImpl(this._self, this._then);

  final Visit _self;
  final $Res Function(Visit) _then;

/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? time = null,Object? referrer = null,Object? source = null,Object? campaign = null,Object? device = null,Object? browser = null,Object? os = null,Object? country = null,Object? region = null,Object? city = null,Object? automated = null,Object? ai = null,}) {
  return _then(Visit(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,referrer: null == referrer ? _self.referrer : referrer // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,campaign: null == campaign ? _self.campaign : campaign // ignore: cast_nullable_to_non_nullable
as String,device: null == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as String,browser: null == browser ? _self.browser : browser // ignore: cast_nullable_to_non_nullable
as String,os: null == os ? _self.os : os // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,automated: null == automated ? _self.automated : automated // ignore: cast_nullable_to_non_nullable
as bool,ai: null == ai ? _self.ai : ai // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Visit].
extension VisitPatterns on Visit {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Visit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Visit() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Visit value)  $default,){
final _that = this;
switch (_that) {
case _Visit():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Visit value)?  $default,){
final _that = this;
switch (_that) {
case _Visit() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  DateTime time,  String referrer,  String source,  String campaign,  String device,  String browser,  String os,  String country,  String region,  String city,  bool automated,  String ai)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Visit() when $default != null:
return $default(_that.code,_that.time,_that.referrer,_that.source,_that.campaign,_that.device,_that.browser,_that.os,_that.country,_that.region,_that.city,_that.automated,_that.ai);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  DateTime time,  String referrer,  String source,  String campaign,  String device,  String browser,  String os,  String country,  String region,  String city,  bool automated,  String ai)  $default,) {final _that = this;
switch (_that) {
case _Visit():
return $default(_that.code,_that.time,_that.referrer,_that.source,_that.campaign,_that.device,_that.browser,_that.os,_that.country,_that.region,_that.city,_that.automated,_that.ai);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  DateTime time,  String referrer,  String source,  String campaign,  String device,  String browser,  String os,  String country,  String region,  String city,  bool automated,  String ai)?  $default,) {final _that = this;
switch (_that) {
case _Visit() when $default != null:
return $default(_that.code,_that.time,_that.referrer,_that.source,_that.campaign,_that.device,_that.browser,_that.os,_that.country,_that.region,_that.city,_that.automated,_that.ai);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Visit implements Visit {
  const _Visit({required this.code, required this.time, this.referrer = '', this.source = '', this.campaign = '', this.device = '', this.browser = '', this.os = '', this.country = '', this.region = '', this.city = '', this.automated = false, this.ai = ''});
  factory _Visit.fromJson(Map<String, dynamic> json) => _$VisitFromJson(json);

@override final  String code;
@override final  DateTime time;
@override@JsonKey() final  String referrer;
@override@JsonKey() final  String source;
@override@JsonKey() final  String campaign;
@override@JsonKey() final  String device;
@override@JsonKey() final  String browser;
@override@JsonKey() final  String os;
@override@JsonKey() final  String country;
@override@JsonKey() final  String region;
@override@JsonKey() final  String city;
@override@JsonKey() final  bool automated;
/// The AI assistant that sent the visitor, or whose bot it was.
@override@JsonKey() final  String ai;

/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VisitCopyWith<_Visit> get copyWith => __$VisitCopyWithImpl<_Visit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VisitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Visit&&(identical(other.code, code) || other.code == code)&&(identical(other.time, time) || other.time == time)&&(identical(other.referrer, referrer) || other.referrer == referrer)&&(identical(other.source, source) || other.source == source)&&(identical(other.campaign, campaign) || other.campaign == campaign)&&(identical(other.device, device) || other.device == device)&&(identical(other.browser, browser) || other.browser == browser)&&(identical(other.os, os) || other.os == os)&&(identical(other.country, country) || other.country == country)&&(identical(other.region, region) || other.region == region)&&(identical(other.city, city) || other.city == city)&&(identical(other.automated, automated) || other.automated == automated)&&(identical(other.ai, ai) || other.ai == ai));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,time,referrer,source,campaign,device,browser,os,country,region,city,automated,ai);
}

@override
String toString() {
    return 'Visit(code: $code, time: $time, referrer: $referrer, source: $source, campaign: $campaign, device: $device, browser: $browser, os: $os, country: $country, region: $region, city: $city, automated: $automated, ai: $ai)';
}


}

/// @nodoc
abstract mixin class _$VisitCopyWith<$Res> implements $VisitCopyWith<$Res> {
  factory _$VisitCopyWith(_Visit value, $Res Function(_Visit) _then) = __$VisitCopyWithImpl;
@override @useResult
$Res call({
 String code, DateTime time, String referrer, String source, String campaign, String device, String browser, String os, String country, String region, String city, bool automated, String ai
});




}
/// @nodoc
class __$VisitCopyWithImpl<$Res>
    implements _$VisitCopyWith<$Res> {
  __$VisitCopyWithImpl(this._self, this._then);

  final _Visit _self;
  final $Res Function(_Visit) _then;

/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? time = null,Object? referrer = null,Object? source = null,Object? campaign = null,Object? device = null,Object? browser = null,Object? os = null,Object? country = null,Object? region = null,Object? city = null,Object? automated = null,Object? ai = null,}) {
  return _then(_Visit(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,referrer: null == referrer ? _self.referrer : referrer // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,campaign: null == campaign ? _self.campaign : campaign // ignore: cast_nullable_to_non_nullable
as String,device: null == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as String,browser: null == browser ? _self.browser : browser // ignore: cast_nullable_to_non_nullable
as String,os: null == os ? _self.os : os // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,automated: null == automated ? _self.automated : automated // ignore: cast_nullable_to_non_nullable
as bool,ai: null == ai ? _self.ai : ai // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Report {

 DateTime get start; List<int> get daily; int get total; int get previous;@JsonKey(fromJson: _readBreakdown) Map<BreakdownKey, List<Count>> get breakdown; List<Visit> get recent;
/// Create a copy of Report
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportCopyWith<Report> get copyWith => _$ReportCopyWithImpl<Report>(this as Report, _$identity);

  /// Serializes this Report to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Report;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Report&&(identical(other.start, _this.start) || other.start == _this.start)&&const DeepCollectionEquality().equals(other.daily, _this.daily)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.previous, _this.previous) || other.previous == _this.previous)&&const DeepCollectionEquality().equals(other.breakdown, _this.breakdown)&&const DeepCollectionEquality().equals(other.recent, _this.recent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Report;
  return Object.hash(runtimeType,_this.start,const DeepCollectionEquality().hash(_this.daily),_this.total,_this.previous,const DeepCollectionEquality().hash(_this.breakdown),const DeepCollectionEquality().hash(_this.recent));
}

@override
String toString() {
  final _this = this as Report;
  return 'Report(start: ${_this.start}, daily: ${_this.daily}, total: ${_this.total}, previous: ${_this.previous}, breakdown: ${_this.breakdown}, recent: ${_this.recent})';
}


}

/// @nodoc
abstract mixin class $ReportCopyWith<$Res>  {
  factory $ReportCopyWith(Report value, $Res Function(Report) _then) = _$ReportCopyWithImpl;
@useResult
$Res call({
 DateTime start, List<int> daily, int total, int previous,@JsonKey(fromJson: _readBreakdown) Map<BreakdownKey, List<Count>> breakdown, List<Visit> recent
});




}
/// @nodoc
class _$ReportCopyWithImpl<$Res>
    implements $ReportCopyWith<$Res> {
  _$ReportCopyWithImpl(this._self, this._then);

  final Report _self;
  final $Res Function(Report) _then;

/// Create a copy of Report
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? daily = null,Object? total = null,Object? previous = null,Object? breakdown = null,Object? recent = null,}) {
  return _then(Report(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,daily: null == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as List<int>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,previous: null == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as int,breakdown: null == breakdown ? _self.breakdown : breakdown // ignore: cast_nullable_to_non_nullable
as Map<BreakdownKey, List<Count>>,recent: null == recent ? _self.recent : recent // ignore: cast_nullable_to_non_nullable
as List<Visit>,
  ));
}

}


/// Adds pattern-matching-related methods to [Report].
extension ReportPatterns on Report {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Report value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Report() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Report value)  $default,){
final _that = this;
switch (_that) {
case _Report():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Report value)?  $default,){
final _that = this;
switch (_that) {
case _Report() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime start,  List<int> daily,  int total,  int previous, @JsonKey(fromJson: _readBreakdown)  Map<BreakdownKey, List<Count>> breakdown,  List<Visit> recent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Report() when $default != null:
return $default(_that.start,_that.daily,_that.total,_that.previous,_that.breakdown,_that.recent);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime start,  List<int> daily,  int total,  int previous, @JsonKey(fromJson: _readBreakdown)  Map<BreakdownKey, List<Count>> breakdown,  List<Visit> recent)  $default,) {final _that = this;
switch (_that) {
case _Report():
return $default(_that.start,_that.daily,_that.total,_that.previous,_that.breakdown,_that.recent);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime start,  List<int> daily,  int total,  int previous, @JsonKey(fromJson: _readBreakdown)  Map<BreakdownKey, List<Count>> breakdown,  List<Visit> recent)?  $default,) {final _that = this;
switch (_that) {
case _Report() when $default != null:
return $default(_that.start,_that.daily,_that.total,_that.previous,_that.breakdown,_that.recent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Report implements Report {
  const _Report({required this.start, required  List<int> daily, required this.total, required this.previous, @JsonKey(fromJson: _readBreakdown) required  Map<BreakdownKey, List<Count>> breakdown,  List<Visit> recent = const <Visit>[]}): _daily = daily,_breakdown = breakdown,_recent = recent;
  factory _Report.fromJson(Map<String, dynamic> json) => _$ReportFromJson(json);

@override final  DateTime start;
 final  List<int> _daily;
@override List<int> get daily {
  if (_daily is EqualUnmodifiableListView) return _daily;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daily);
}

@override final  int total;
@override final  int previous;
 final  Map<BreakdownKey, List<Count>> _breakdown;
@override@JsonKey(fromJson: _readBreakdown) Map<BreakdownKey, List<Count>> get breakdown {
  if (_breakdown is EqualUnmodifiableMapView) return _breakdown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_breakdown);
}

 final  List<Visit> _recent;
@override@JsonKey() List<Visit> get recent {
  if (_recent is EqualUnmodifiableListView) return _recent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recent);
}


/// Create a copy of Report
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportCopyWith<_Report> get copyWith => __$ReportCopyWithImpl<_Report>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReportToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Report&&(identical(other.start, start) || other.start == start)&&const DeepCollectionEquality().equals(other.daily, _daily)&&(identical(other.total, total) || other.total == total)&&(identical(other.previous, previous) || other.previous == previous)&&const DeepCollectionEquality().equals(other.breakdown, _breakdown)&&const DeepCollectionEquality().equals(other.recent, _recent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,start,const DeepCollectionEquality().hash(_daily),total,previous,const DeepCollectionEquality().hash(_breakdown),const DeepCollectionEquality().hash(_recent));
}

@override
String toString() {
    return 'Report(start: $start, daily: $daily, total: $total, previous: $previous, breakdown: $breakdown, recent: $recent)';
}


}

/// @nodoc
abstract mixin class _$ReportCopyWith<$Res> implements $ReportCopyWith<$Res> {
  factory _$ReportCopyWith(_Report value, $Res Function(_Report) _then) = __$ReportCopyWithImpl;
@override @useResult
$Res call({
 DateTime start, List<int> daily, int total, int previous,@JsonKey(fromJson: _readBreakdown) Map<BreakdownKey, List<Count>> breakdown, List<Visit> recent
});




}
/// @nodoc
class __$ReportCopyWithImpl<$Res>
    implements _$ReportCopyWith<$Res> {
  __$ReportCopyWithImpl(this._self, this._then);

  final _Report _self;
  final $Res Function(_Report) _then;

/// Create a copy of Report
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? daily = null,Object? total = null,Object? previous = null,Object? breakdown = null,Object? recent = null,}) {
  return _then(_Report(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,daily: null == daily ? _self._daily : daily // ignore: cast_nullable_to_non_nullable
as List<int>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,previous: null == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as int,breakdown: null == breakdown ? _self._breakdown : breakdown // ignore: cast_nullable_to_non_nullable
as Map<BreakdownKey, List<Count>>,recent: null == recent ? _self._recent : recent // ignore: cast_nullable_to_non_nullable
as List<Visit>,
  ));
}


}

// dart format on
