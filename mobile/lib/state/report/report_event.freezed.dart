// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportEvent {

 String? get code; Days? get days; bool? get excludeBots;
/// Create a copy of ReportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportEventCopyWith<ReportEvent> get copyWith => _$ReportEventCopyWithImpl<ReportEvent>(this as ReportEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportEvent&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.days, _this.days) || other.days == _this.days)&&(identical(other.excludeBots, _this.excludeBots) || other.excludeBots == _this.excludeBots));
}


@override
int get hashCode {
  final _this = this as ReportEvent;
  return Object.hash(runtimeType,_this.code,_this.days,_this.excludeBots);
}

@override
String toString() {
  final _this = this as ReportEvent;
  return 'ReportEvent(code: ${_this.code}, days: ${_this.days}, excludeBots: ${_this.excludeBots})';
}


}

/// @nodoc
abstract mixin class $ReportEventCopyWith<$Res>  {
  factory $ReportEventCopyWith(ReportEvent value, $Res Function(ReportEvent) _then) = _$ReportEventCopyWithImpl;
@useResult
$Res call({
 String? code, Days? days, bool? excludeBots
});




}
/// @nodoc
class _$ReportEventCopyWithImpl<$Res>
    implements $ReportEventCopyWith<$Res> {
  _$ReportEventCopyWithImpl(this._self, this._then);

  final ReportEvent _self;
  final $Res Function(ReportEvent) _then;

/// Create a copy of ReportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = freezed,Object? days = freezed,Object? excludeBots = freezed,}) {
  return _then(ReportEvent.load(
code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as Days?,excludeBots: freezed == excludeBots ? _self.excludeBots : excludeBots // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportEvent].
extension ReportEventPatterns on ReportEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReportLoad value)?  load,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReportLoad() when load != null:
return load(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReportLoad value)  load,}){
final _that = this;
switch (_that) {
case ReportLoad():
return load(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReportLoad value)?  load,}){
final _that = this;
switch (_that) {
case ReportLoad() when load != null:
return load(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? code,  Days? days,  bool? excludeBots)?  load,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReportLoad() when load != null:
return load(_that.code,_that.days,_that.excludeBots);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? code,  Days? days,  bool? excludeBots)  load,}) {final _that = this;
switch (_that) {
case ReportLoad():
return load(_that.code,_that.days,_that.excludeBots);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? code,  Days? days,  bool? excludeBots)?  load,}) {final _that = this;
switch (_that) {
case ReportLoad() when load != null:
return load(_that.code,_that.days,_that.excludeBots);case _:
  return null;

}
}

}

/// @nodoc


class ReportLoad implements ReportEvent {
  const ReportLoad({this.code, this.days, this.excludeBots});
  

@override final  String? code;
@override final  Days? days;
@override final  bool? excludeBots;

/// Create a copy of ReportEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportLoadCopyWith<ReportLoad> get copyWith => _$ReportLoadCopyWithImpl<ReportLoad>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportLoad&&(identical(other.code, code) || other.code == code)&&(identical(other.days, days) || other.days == days)&&(identical(other.excludeBots, excludeBots) || other.excludeBots == excludeBots));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,days,excludeBots);
}

@override
String toString() {
    return 'ReportEvent.load(code: $code, days: $days, excludeBots: $excludeBots)';
}


}

/// @nodoc
abstract mixin class $ReportLoadCopyWith<$Res> implements $ReportEventCopyWith<$Res> {
  factory $ReportLoadCopyWith(ReportLoad value, $Res Function(ReportLoad) _then) = _$ReportLoadCopyWithImpl;
@override @useResult
$Res call({
 String? code, Days? days, bool? excludeBots
});




}
/// @nodoc
class _$ReportLoadCopyWithImpl<$Res>
    implements $ReportLoadCopyWith<$Res> {
  _$ReportLoadCopyWithImpl(this._self, this._then);

  final ReportLoad _self;
  final $Res Function(ReportLoad) _then;

/// Create a copy of ReportEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = freezed,Object? days = freezed,Object? excludeBots = freezed,}) {
  return _then(ReportLoad(
code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as Days?,excludeBots: freezed == excludeBots ? _self.excludeBots : excludeBots // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
