// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'visit_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VisitRecord {

 DateTime get at; Map<String, int> get baseline;/// Null until there was an earlier visit to compare with.
 DateTime? get baselineAt; Map<String, int> get latest;
/// Create a copy of VisitRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VisitRecordCopyWith<VisitRecord> get copyWith => _$VisitRecordCopyWithImpl<VisitRecord>(this as VisitRecord, _$identity);

  /// Serializes this VisitRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VisitRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VisitRecord&&(identical(other.at, _this.at) || other.at == _this.at)&&const DeepCollectionEquality().equals(other.baseline, _this.baseline)&&(identical(other.baselineAt, _this.baselineAt) || other.baselineAt == _this.baselineAt)&&const DeepCollectionEquality().equals(other.latest, _this.latest));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VisitRecord;
  return Object.hash(runtimeType,_this.at,const DeepCollectionEquality().hash(_this.baseline),_this.baselineAt,const DeepCollectionEquality().hash(_this.latest));
}

@override
String toString() {
  final _this = this as VisitRecord;
  return 'VisitRecord(at: ${_this.at}, baseline: ${_this.baseline}, baselineAt: ${_this.baselineAt}, latest: ${_this.latest})';
}


}

/// @nodoc
abstract mixin class $VisitRecordCopyWith<$Res>  {
  factory $VisitRecordCopyWith(VisitRecord value, $Res Function(VisitRecord) _then) = _$VisitRecordCopyWithImpl;
@useResult
$Res call({
 DateTime at, Map<String, int> baseline, DateTime? baselineAt, Map<String, int> latest
});




}
/// @nodoc
class _$VisitRecordCopyWithImpl<$Res>
    implements $VisitRecordCopyWith<$Res> {
  _$VisitRecordCopyWithImpl(this._self, this._then);

  final VisitRecord _self;
  final $Res Function(VisitRecord) _then;

/// Create a copy of VisitRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? at = null,Object? baseline = null,Object? baselineAt = freezed,Object? latest = null,}) {
  return _then(VisitRecord(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,baseline: null == baseline ? _self.baseline : baseline // ignore: cast_nullable_to_non_nullable
as Map<String, int>,baselineAt: freezed == baselineAt ? _self.baselineAt : baselineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,latest: null == latest ? _self.latest : latest // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [VisitRecord].
extension VisitRecordPatterns on VisitRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VisitRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VisitRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VisitRecord value)  $default,){
final _that = this;
switch (_that) {
case _VisitRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VisitRecord value)?  $default,){
final _that = this;
switch (_that) {
case _VisitRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime at,  Map<String, int> baseline,  DateTime? baselineAt,  Map<String, int> latest)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VisitRecord() when $default != null:
return $default(_that.at,_that.baseline,_that.baselineAt,_that.latest);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime at,  Map<String, int> baseline,  DateTime? baselineAt,  Map<String, int> latest)  $default,) {final _that = this;
switch (_that) {
case _VisitRecord():
return $default(_that.at,_that.baseline,_that.baselineAt,_that.latest);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime at,  Map<String, int> baseline,  DateTime? baselineAt,  Map<String, int> latest)?  $default,) {final _that = this;
switch (_that) {
case _VisitRecord() when $default != null:
return $default(_that.at,_that.baseline,_that.baselineAt,_that.latest);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VisitRecord extends VisitRecord {
  const _VisitRecord({required this.at, required  Map<String, int> baseline, this.baselineAt, required  Map<String, int> latest}): _baseline = baseline,_latest = latest,super._();
  factory _VisitRecord.fromJson(Map<String, dynamic> json) => _$VisitRecordFromJson(json);

@override final  DateTime at;
 final  Map<String, int> _baseline;
@override Map<String, int> get baseline {
  if (_baseline is EqualUnmodifiableMapView) return _baseline;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_baseline);
}

/// Null until there was an earlier visit to compare with.
@override final  DateTime? baselineAt;
 final  Map<String, int> _latest;
@override Map<String, int> get latest {
  if (_latest is EqualUnmodifiableMapView) return _latest;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_latest);
}


/// Create a copy of VisitRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VisitRecordCopyWith<_VisitRecord> get copyWith => __$VisitRecordCopyWithImpl<_VisitRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VisitRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VisitRecord&&(identical(other.at, at) || other.at == at)&&const DeepCollectionEquality().equals(other.baseline, _baseline)&&(identical(other.baselineAt, baselineAt) || other.baselineAt == baselineAt)&&const DeepCollectionEquality().equals(other.latest, _latest));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,at,const DeepCollectionEquality().hash(_baseline),baselineAt,const DeepCollectionEquality().hash(_latest));
}

@override
String toString() {
    return 'VisitRecord(at: $at, baseline: $baseline, baselineAt: $baselineAt, latest: $latest)';
}


}

/// @nodoc
abstract mixin class _$VisitRecordCopyWith<$Res> implements $VisitRecordCopyWith<$Res> {
  factory _$VisitRecordCopyWith(_VisitRecord value, $Res Function(_VisitRecord) _then) = __$VisitRecordCopyWithImpl;
@override @useResult
$Res call({
 DateTime at, Map<String, int> baseline, DateTime? baselineAt, Map<String, int> latest
});




}
/// @nodoc
class __$VisitRecordCopyWithImpl<$Res>
    implements _$VisitRecordCopyWith<$Res> {
  __$VisitRecordCopyWithImpl(this._self, this._then);

  final _VisitRecord _self;
  final $Res Function(_VisitRecord) _then;

/// Create a copy of VisitRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = null,Object? baseline = null,Object? baselineAt = freezed,Object? latest = null,}) {
  return _then(_VisitRecord(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,baseline: null == baseline ? _self._baseline : baseline // ignore: cast_nullable_to_non_nullable
as Map<String, int>,baselineAt: freezed == baselineAt ? _self.baselineAt : baselineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,latest: null == latest ? _self._latest : latest // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}

/// @nodoc
mixin _$News {

 DateTime get since; int get clicks; ({int clicks, String code,})? get top;
/// Create a copy of News
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewsCopyWith<News> get copyWith => _$NewsCopyWithImpl<News>(this as News, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as News;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is News&&(identical(other.since, _this.since) || other.since == _this.since)&&(identical(other.clicks, _this.clicks) || other.clicks == _this.clicks)&&(identical(other.top, _this.top) || other.top == _this.top));
}


@override
int get hashCode {
  final _this = this as News;
  return Object.hash(runtimeType,_this.since,_this.clicks,_this.top);
}

@override
String toString() {
  final _this = this as News;
  return 'News(since: ${_this.since}, clicks: ${_this.clicks}, top: ${_this.top})';
}


}

/// @nodoc
abstract mixin class $NewsCopyWith<$Res>  {
  factory $NewsCopyWith(News value, $Res Function(News) _then) = _$NewsCopyWithImpl;
@useResult
$Res call({
 DateTime since, int clicks, ({int clicks, String code,})? top
});




}
/// @nodoc
class _$NewsCopyWithImpl<$Res>
    implements $NewsCopyWith<$Res> {
  _$NewsCopyWithImpl(this._self, this._then);

  final News _self;
  final $Res Function(News) _then;

/// Create a copy of News
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? since = null,Object? clicks = null,Object? top = freezed,}) {
  return _then(News(
since: null == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime,clicks: null == clicks ? _self.clicks : clicks // ignore: cast_nullable_to_non_nullable
as int,top: freezed == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as ({int clicks, String code,})?,
  ));
}

}


/// Adds pattern-matching-related methods to [News].
extension NewsPatterns on News {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _News value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _News() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _News value)  $default,){
final _that = this;
switch (_that) {
case _News():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _News value)?  $default,){
final _that = this;
switch (_that) {
case _News() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime since,  int clicks,  ({int clicks, String code,})? top)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _News() when $default != null:
return $default(_that.since,_that.clicks,_that.top);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime since,  int clicks,  ({int clicks, String code,})? top)  $default,) {final _that = this;
switch (_that) {
case _News():
return $default(_that.since,_that.clicks,_that.top);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime since,  int clicks,  ({int clicks, String code,})? top)?  $default,) {final _that = this;
switch (_that) {
case _News() when $default != null:
return $default(_that.since,_that.clicks,_that.top);case _:
  return null;

}
}

}

/// @nodoc


class _News implements News {
  const _News({required this.since, required this.clicks, this.top});
  

@override final  DateTime since;
@override final  int clicks;
@override final  ({int clicks, String code,})? top;

/// Create a copy of News
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewsCopyWith<_News> get copyWith => __$NewsCopyWithImpl<_News>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _News&&(identical(other.since, since) || other.since == since)&&(identical(other.clicks, clicks) || other.clicks == clicks)&&(identical(other.top, top) || other.top == top));
}


@override
int get hashCode {
    return Object.hash(runtimeType,since,clicks,top);
}

@override
String toString() {
    return 'News(since: $since, clicks: $clicks, top: $top)';
}


}

/// @nodoc
abstract mixin class _$NewsCopyWith<$Res> implements $NewsCopyWith<$Res> {
  factory _$NewsCopyWith(_News value, $Res Function(_News) _then) = __$NewsCopyWithImpl;
@override @useResult
$Res call({
 DateTime since, int clicks, ({int clicks, String code,})? top
});




}
/// @nodoc
class __$NewsCopyWithImpl<$Res>
    implements _$NewsCopyWith<$Res> {
  __$NewsCopyWithImpl(this._self, this._then);

  final _News _self;
  final $Res Function(_News) _then;

/// Create a copy of News
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? since = null,Object? clicks = null,Object? top = freezed,}) {
  return _then(_News(
since: null == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime,clicks: null == clicks ? _self.clicks : clicks // ignore: cast_nullable_to_non_nullable
as int,top: freezed == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as ({int clicks, String code,})?,
  ));
}


}

// dart format on
