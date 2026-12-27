// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tips.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Tip {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Tip);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Tip()';
}


}

/// @nodoc
class $TipCopyWith<$Res>  {
$TipCopyWith(Tip _, $Res Function(Tip) __);
}


/// Adds pattern-matching-related methods to [Tip].
extension TipPatterns on Tip {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WeekdayTip value)?  weekday,TResult Function( SourceTip value)?  source,TResult Function( DeviceTip value)?  device,TResult Function( QuietTip value)?  quiet,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WeekdayTip() when weekday != null:
return weekday(_that);case SourceTip() when source != null:
return source(_that);case DeviceTip() when device != null:
return device(_that);case QuietTip() when quiet != null:
return quiet(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WeekdayTip value)  weekday,required TResult Function( SourceTip value)  source,required TResult Function( DeviceTip value)  device,required TResult Function( QuietTip value)  quiet,}){
final _that = this;
switch (_that) {
case WeekdayTip():
return weekday(_that);case SourceTip():
return source(_that);case DeviceTip():
return device(_that);case QuietTip():
return quiet(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WeekdayTip value)?  weekday,TResult? Function( SourceTip value)?  source,TResult? Function( DeviceTip value)?  device,TResult? Function( QuietTip value)?  quiet,}){
final _that = this;
switch (_that) {
case WeekdayTip() when weekday != null:
return weekday(_that);case SourceTip() when source != null:
return source(_that);case DeviceTip() when device != null:
return device(_that);case QuietTip() when quiet != null:
return quiet(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int day,  double share)?  weekday,TResult Function( String name,  double share)?  source,TResult Function( String name,  double share)?  device,TResult Function( List<String> codes)?  quiet,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WeekdayTip() when weekday != null:
return weekday(_that.day,_that.share);case SourceTip() when source != null:
return source(_that.name,_that.share);case DeviceTip() when device != null:
return device(_that.name,_that.share);case QuietTip() when quiet != null:
return quiet(_that.codes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int day,  double share)  weekday,required TResult Function( String name,  double share)  source,required TResult Function( String name,  double share)  device,required TResult Function( List<String> codes)  quiet,}) {final _that = this;
switch (_that) {
case WeekdayTip():
return weekday(_that.day,_that.share);case SourceTip():
return source(_that.name,_that.share);case DeviceTip():
return device(_that.name,_that.share);case QuietTip():
return quiet(_that.codes);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int day,  double share)?  weekday,TResult? Function( String name,  double share)?  source,TResult? Function( String name,  double share)?  device,TResult? Function( List<String> codes)?  quiet,}) {final _that = this;
switch (_that) {
case WeekdayTip() when weekday != null:
return weekday(_that.day,_that.share);case SourceTip() when source != null:
return source(_that.name,_that.share);case DeviceTip() when device != null:
return device(_that.name,_that.share);case QuietTip() when quiet != null:
return quiet(_that.codes);case _:
  return null;

}
}

}

/// @nodoc


class WeekdayTip implements Tip {
  const WeekdayTip(this.day, this.share);
  

 final  int day;
 final  double share;

/// Create a copy of Tip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeekdayTipCopyWith<WeekdayTip> get copyWith => _$WeekdayTipCopyWithImpl<WeekdayTip>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeekdayTip&&(identical(other.day, day) || other.day == day)&&(identical(other.share, share) || other.share == share));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day,share);
}

@override
String toString() {
    return 'Tip.weekday(day: $day, share: $share)';
}


}

/// @nodoc
abstract mixin class $WeekdayTipCopyWith<$Res> implements $TipCopyWith<$Res> {
  factory $WeekdayTipCopyWith(WeekdayTip value, $Res Function(WeekdayTip) _then) = _$WeekdayTipCopyWithImpl;
@useResult
$Res call({
 int day, double share
});




}
/// @nodoc
class _$WeekdayTipCopyWithImpl<$Res>
    implements $WeekdayTipCopyWith<$Res> {
  _$WeekdayTipCopyWithImpl(this._self, this._then);

  final WeekdayTip _self;
  final $Res Function(WeekdayTip) _then;

/// Create a copy of Tip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? day = null,Object? share = null,}) {
  return _then(WeekdayTip(
null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,null == share ? _self.share : share // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class SourceTip implements Tip {
  const SourceTip(this.name, this.share);
  

 final  String name;
 final  double share;

/// Create a copy of Tip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SourceTipCopyWith<SourceTip> get copyWith => _$SourceTipCopyWithImpl<SourceTip>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SourceTip&&(identical(other.name, name) || other.name == name)&&(identical(other.share, share) || other.share == share));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,share);
}

@override
String toString() {
    return 'Tip.source(name: $name, share: $share)';
}


}

/// @nodoc
abstract mixin class $SourceTipCopyWith<$Res> implements $TipCopyWith<$Res> {
  factory $SourceTipCopyWith(SourceTip value, $Res Function(SourceTip) _then) = _$SourceTipCopyWithImpl;
@useResult
$Res call({
 String name, double share
});




}
/// @nodoc
class _$SourceTipCopyWithImpl<$Res>
    implements $SourceTipCopyWith<$Res> {
  _$SourceTipCopyWithImpl(this._self, this._then);

  final SourceTip _self;
  final $Res Function(SourceTip) _then;

/// Create a copy of Tip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? share = null,}) {
  return _then(SourceTip(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,null == share ? _self.share : share // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class DeviceTip implements Tip {
  const DeviceTip(this.name, this.share);
  

 final  String name;
 final  double share;

/// Create a copy of Tip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceTipCopyWith<DeviceTip> get copyWith => _$DeviceTipCopyWithImpl<DeviceTip>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceTip&&(identical(other.name, name) || other.name == name)&&(identical(other.share, share) || other.share == share));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,share);
}

@override
String toString() {
    return 'Tip.device(name: $name, share: $share)';
}


}

/// @nodoc
abstract mixin class $DeviceTipCopyWith<$Res> implements $TipCopyWith<$Res> {
  factory $DeviceTipCopyWith(DeviceTip value, $Res Function(DeviceTip) _then) = _$DeviceTipCopyWithImpl;
@useResult
$Res call({
 String name, double share
});




}
/// @nodoc
class _$DeviceTipCopyWithImpl<$Res>
    implements $DeviceTipCopyWith<$Res> {
  _$DeviceTipCopyWithImpl(this._self, this._then);

  final DeviceTip _self;
  final $Res Function(DeviceTip) _then;

/// Create a copy of Tip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? share = null,}) {
  return _then(DeviceTip(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,null == share ? _self.share : share // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class QuietTip implements Tip {
  const QuietTip( List<String> codes): _codes = codes;
  

 final  List<String> _codes;
 List<String> get codes {
  if (_codes is EqualUnmodifiableListView) return _codes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_codes);
}


/// Create a copy of Tip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuietTipCopyWith<QuietTip> get copyWith => _$QuietTipCopyWithImpl<QuietTip>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuietTip&&const DeepCollectionEquality().equals(other.codes, _codes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_codes));
}

@override
String toString() {
    return 'Tip.quiet(codes: $codes)';
}


}

/// @nodoc
abstract mixin class $QuietTipCopyWith<$Res> implements $TipCopyWith<$Res> {
  factory $QuietTipCopyWith(QuietTip value, $Res Function(QuietTip) _then) = _$QuietTipCopyWithImpl;
@useResult
$Res call({
 List<String> codes
});




}
/// @nodoc
class _$QuietTipCopyWithImpl<$Res>
    implements $QuietTipCopyWith<$Res> {
  _$QuietTipCopyWithImpl(this._self, this._then);

  final QuietTip _self;
  final $Res Function(QuietTip) _then;

/// Create a copy of Tip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? codes = null,}) {
  return _then(QuietTip(
null == codes ? _self._codes : codes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
