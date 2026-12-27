// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportState {

/// The link the report is about. Empty means all of them.
 String get code;/// What was asked for.
 Days get days; bool get excludeBots;/// The last answer, and the range it covers. It stays up while the next one
/// loads, so labels always match the numbers.
 Report? get report; Days get covered; String? get error;
/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportStateCopyWith<ReportState> get copyWith => _$ReportStateCopyWithImpl<ReportState>(this as ReportState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportState&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.days, _this.days) || other.days == _this.days)&&(identical(other.excludeBots, _this.excludeBots) || other.excludeBots == _this.excludeBots)&&(identical(other.report, _this.report) || other.report == _this.report)&&(identical(other.covered, _this.covered) || other.covered == _this.covered)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as ReportState;
  return Object.hash(runtimeType,_this.code,_this.days,_this.excludeBots,_this.report,_this.covered,_this.error);
}

@override
String toString() {
  final _this = this as ReportState;
  return 'ReportState(code: ${_this.code}, days: ${_this.days}, excludeBots: ${_this.excludeBots}, report: ${_this.report}, covered: ${_this.covered}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $ReportStateCopyWith<$Res>  {
  factory $ReportStateCopyWith(ReportState value, $Res Function(ReportState) _then) = _$ReportStateCopyWithImpl;
@useResult
$Res call({
 String code, Days days, bool excludeBots, Report? report, Days covered, String? error
});


$ReportCopyWith<$Res>? get report;

}
/// @nodoc
class _$ReportStateCopyWithImpl<$Res>
    implements $ReportStateCopyWith<$Res> {
  _$ReportStateCopyWithImpl(this._self, this._then);

  final ReportState _self;
  final $Res Function(ReportState) _then;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? days = null,Object? excludeBots = null,Object? report = freezed,Object? covered = null,Object? error = freezed,}) {
  return _then(ReportState(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as Days,excludeBots: null == excludeBots ? _self.excludeBots : excludeBots // ignore: cast_nullable_to_non_nullable
as bool,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as Report?,covered: null == covered ? _self.covered : covered // ignore: cast_nullable_to_non_nullable
as Days,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $ReportCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReportState].
extension ReportStatePatterns on ReportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportState value)  $default,){
final _that = this;
switch (_that) {
case _ReportState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportState value)?  $default,){
final _that = this;
switch (_that) {
case _ReportState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  Days days,  bool excludeBots,  Report? report,  Days covered,  String? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportState() when $default != null:
return $default(_that.code,_that.days,_that.excludeBots,_that.report,_that.covered,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  Days days,  bool excludeBots,  Report? report,  Days covered,  String? error)  $default,) {final _that = this;
switch (_that) {
case _ReportState():
return $default(_that.code,_that.days,_that.excludeBots,_that.report,_that.covered,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  Days days,  bool excludeBots,  Report? report,  Days covered,  String? error)?  $default,) {final _that = this;
switch (_that) {
case _ReportState() when $default != null:
return $default(_that.code,_that.days,_that.excludeBots,_that.report,_that.covered,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _ReportState implements ReportState {
  const _ReportState({this.code = '', this.days = Days.month, this.excludeBots = false, this.report, this.covered = Days.month, this.error});
  

/// The link the report is about. Empty means all of them.
@override@JsonKey() final  String code;
/// What was asked for.
@override@JsonKey() final  Days days;
@override@JsonKey() final  bool excludeBots;
/// The last answer, and the range it covers. It stays up while the next one
/// loads, so labels always match the numbers.
@override final  Report? report;
@override@JsonKey() final  Days covered;
@override final  String? error;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportStateCopyWith<_ReportState> get copyWith => __$ReportStateCopyWithImpl<_ReportState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportState&&(identical(other.code, code) || other.code == code)&&(identical(other.days, days) || other.days == days)&&(identical(other.excludeBots, excludeBots) || other.excludeBots == excludeBots)&&(identical(other.report, report) || other.report == report)&&(identical(other.covered, covered) || other.covered == covered)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,days,excludeBots,report,covered,error);
}

@override
String toString() {
    return 'ReportState(code: $code, days: $days, excludeBots: $excludeBots, report: $report, covered: $covered, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ReportStateCopyWith<$Res> implements $ReportStateCopyWith<$Res> {
  factory _$ReportStateCopyWith(_ReportState value, $Res Function(_ReportState) _then) = __$ReportStateCopyWithImpl;
@override @useResult
$Res call({
 String code, Days days, bool excludeBots, Report? report, Days covered, String? error
});


@override $ReportCopyWith<$Res>? get report;

}
/// @nodoc
class __$ReportStateCopyWithImpl<$Res>
    implements _$ReportStateCopyWith<$Res> {
  __$ReportStateCopyWithImpl(this._self, this._then);

  final _ReportState _self;
  final $Res Function(_ReportState) _then;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? days = null,Object? excludeBots = null,Object? report = freezed,Object? covered = null,Object? error = freezed,}) {
  return _then(_ReportState(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as Days,excludeBots: null == excludeBots ? _self.excludeBots : excludeBots // ignore: cast_nullable_to_non_nullable
as bool,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as Report?,covered: null == covered ? _self.covered : covered // ignore: cast_nullable_to_non_nullable
as Days,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $ReportCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}

// dart format on
