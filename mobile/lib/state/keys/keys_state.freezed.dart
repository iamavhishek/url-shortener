// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'keys_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$KeysState {

/// Null until the first answer arrives.
 List<ApiKey>? get keys; bool get loading; String? get error;/// Creating or deleting a key.
 bool get busy; String? get changeError;/// The full new key, which is shown only once.
 String? get secret;
/// Create a copy of KeysState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeysStateCopyWith<KeysState> get copyWith => _$KeysStateCopyWithImpl<KeysState>(this as KeysState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as KeysState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KeysState&&const DeepCollectionEquality().equals(other.keys, _this.keys)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.changeError, _this.changeError) || other.changeError == _this.changeError)&&(identical(other.secret, _this.secret) || other.secret == _this.secret));
}


@override
int get hashCode {
  final _this = this as KeysState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.keys),_this.loading,_this.error,_this.busy,_this.changeError,_this.secret);
}



}

/// @nodoc
abstract mixin class $KeysStateCopyWith<$Res>  {
  factory $KeysStateCopyWith(KeysState value, $Res Function(KeysState) _then) = _$KeysStateCopyWithImpl;
@useResult
$Res call({
 List<ApiKey>? keys, bool loading, String? error, bool busy, String? changeError, String? secret
});




}
/// @nodoc
class _$KeysStateCopyWithImpl<$Res>
    implements $KeysStateCopyWith<$Res> {
  _$KeysStateCopyWithImpl(this._self, this._then);

  final KeysState _self;
  final $Res Function(KeysState) _then;

/// Create a copy of KeysState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? keys = freezed,Object? loading = null,Object? error = freezed,Object? busy = null,Object? changeError = freezed,Object? secret = freezed,}) {
  return _then(KeysState(
keys: freezed == keys ? _self.keys : keys // ignore: cast_nullable_to_non_nullable
as List<ApiKey>?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,changeError: freezed == changeError ? _self.changeError : changeError // ignore: cast_nullable_to_non_nullable
as String?,secret: freezed == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [KeysState].
extension KeysStatePatterns on KeysState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KeysState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KeysState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KeysState value)  $default,){
final _that = this;
switch (_that) {
case _KeysState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KeysState value)?  $default,){
final _that = this;
switch (_that) {
case _KeysState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ApiKey>? keys,  bool loading,  String? error,  bool busy,  String? changeError,  String? secret)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KeysState() when $default != null:
return $default(_that.keys,_that.loading,_that.error,_that.busy,_that.changeError,_that.secret);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ApiKey>? keys,  bool loading,  String? error,  bool busy,  String? changeError,  String? secret)  $default,) {final _that = this;
switch (_that) {
case _KeysState():
return $default(_that.keys,_that.loading,_that.error,_that.busy,_that.changeError,_that.secret);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ApiKey>? keys,  bool loading,  String? error,  bool busy,  String? changeError,  String? secret)?  $default,) {final _that = this;
switch (_that) {
case _KeysState() when $default != null:
return $default(_that.keys,_that.loading,_that.error,_that.busy,_that.changeError,_that.secret);case _:
  return null;

}
}

}

/// @nodoc


class _KeysState implements KeysState {
  const _KeysState({ List<ApiKey>? keys, this.loading = false, this.error, this.busy = false, this.changeError, this.secret}): _keys = keys;
  

/// Null until the first answer arrives.
 final  List<ApiKey>? _keys;
/// Null until the first answer arrives.
@override List<ApiKey>? get keys {
  final value = _keys;
  if (value == null) return null;
  if (_keys is EqualUnmodifiableListView) return _keys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  bool loading;
@override final  String? error;
/// Creating or deleting a key.
@override@JsonKey() final  bool busy;
@override final  String? changeError;
/// The full new key, which is shown only once.
@override final  String? secret;

/// Create a copy of KeysState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KeysStateCopyWith<_KeysState> get copyWith => __$KeysStateCopyWithImpl<_KeysState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KeysState&&const DeepCollectionEquality().equals(other.keys, _keys)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.error, error) || other.error == error)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.changeError, changeError) || other.changeError == changeError)&&(identical(other.secret, secret) || other.secret == secret));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_keys),loading,error,busy,changeError,secret);
}



}

/// @nodoc
abstract mixin class _$KeysStateCopyWith<$Res> implements $KeysStateCopyWith<$Res> {
  factory _$KeysStateCopyWith(_KeysState value, $Res Function(_KeysState) _then) = __$KeysStateCopyWithImpl;
@override @useResult
$Res call({
 List<ApiKey>? keys, bool loading, String? error, bool busy, String? changeError, String? secret
});




}
/// @nodoc
class __$KeysStateCopyWithImpl<$Res>
    implements _$KeysStateCopyWith<$Res> {
  __$KeysStateCopyWithImpl(this._self, this._then);

  final _KeysState _self;
  final $Res Function(_KeysState) _then;

/// Create a copy of KeysState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? keys = freezed,Object? loading = null,Object? error = freezed,Object? busy = null,Object? changeError = freezed,Object? secret = freezed,}) {
  return _then(_KeysState(
keys: freezed == keys ? _self._keys : keys // ignore: cast_nullable_to_non_nullable
as List<ApiKey>?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,changeError: freezed == changeError ? _self.changeError : changeError // ignore: cast_nullable_to_non_nullable
as String?,secret: freezed == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
