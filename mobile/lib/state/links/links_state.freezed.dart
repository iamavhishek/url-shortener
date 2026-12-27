// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'links_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LinksState {

/// Null until the first answer arrives.
 List<Link>? get owned; News? get news; bool get loading; String? get error;/// Looking around with sample data.
 bool get demo; bool get creating; Link? get created; String? get createError;/// The link being deleted.
 String? get deleting; String? get deleteError;
/// Create a copy of LinksState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinksStateCopyWith<LinksState> get copyWith => _$LinksStateCopyWithImpl<LinksState>(this as LinksState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LinksState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinksState&&const DeepCollectionEquality().equals(other.owned, _this.owned)&&(identical(other.news, _this.news) || other.news == _this.news)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.demo, _this.demo) || other.demo == _this.demo)&&(identical(other.creating, _this.creating) || other.creating == _this.creating)&&(identical(other.created, _this.created) || other.created == _this.created)&&(identical(other.createError, _this.createError) || other.createError == _this.createError)&&(identical(other.deleting, _this.deleting) || other.deleting == _this.deleting)&&(identical(other.deleteError, _this.deleteError) || other.deleteError == _this.deleteError));
}


@override
int get hashCode {
  final _this = this as LinksState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.owned),_this.news,_this.loading,_this.error,_this.demo,_this.creating,_this.created,_this.createError,_this.deleting,_this.deleteError);
}

@override
String toString() {
  final _this = this as LinksState;
  return 'LinksState(owned: ${_this.owned}, news: ${_this.news}, loading: ${_this.loading}, error: ${_this.error}, demo: ${_this.demo}, creating: ${_this.creating}, created: ${_this.created}, createError: ${_this.createError}, deleting: ${_this.deleting}, deleteError: ${_this.deleteError})';
}


}

/// @nodoc
abstract mixin class $LinksStateCopyWith<$Res>  {
  factory $LinksStateCopyWith(LinksState value, $Res Function(LinksState) _then) = _$LinksStateCopyWithImpl;
@useResult
$Res call({
 List<Link>? owned, News? news, bool loading, String? error, bool demo, bool creating, Link? created, String? createError, String? deleting, String? deleteError
});


$NewsCopyWith<$Res>? get news;$LinkCopyWith<$Res>? get created;

}
/// @nodoc
class _$LinksStateCopyWithImpl<$Res>
    implements $LinksStateCopyWith<$Res> {
  _$LinksStateCopyWithImpl(this._self, this._then);

  final LinksState _self;
  final $Res Function(LinksState) _then;

/// Create a copy of LinksState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? owned = freezed,Object? news = freezed,Object? loading = null,Object? error = freezed,Object? demo = null,Object? creating = null,Object? created = freezed,Object? createError = freezed,Object? deleting = freezed,Object? deleteError = freezed,}) {
  return _then(LinksState(
owned: freezed == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as List<Link>?,news: freezed == news ? _self.news : news // ignore: cast_nullable_to_non_nullable
as News?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,demo: null == demo ? _self.demo : demo // ignore: cast_nullable_to_non_nullable
as bool,creating: null == creating ? _self.creating : creating // ignore: cast_nullable_to_non_nullable
as bool,created: freezed == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as Link?,createError: freezed == createError ? _self.createError : createError // ignore: cast_nullable_to_non_nullable
as String?,deleting: freezed == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as String?,deleteError: freezed == deleteError ? _self.deleteError : deleteError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of LinksState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NewsCopyWith<$Res>? get news {
    if (_self.news == null) {
    return null;
  }

  return $NewsCopyWith<$Res>(_self.news!, (value) {
    return _then(_self.copyWith(news: value));
  });
}/// Create a copy of LinksState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LinkCopyWith<$Res>? get created {
    if (_self.created == null) {
    return null;
  }

  return $LinkCopyWith<$Res>(_self.created!, (value) {
    return _then(_self.copyWith(created: value));
  });
}
}


/// Adds pattern-matching-related methods to [LinksState].
extension LinksStatePatterns on LinksState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinksState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinksState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinksState value)  $default,){
final _that = this;
switch (_that) {
case _LinksState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinksState value)?  $default,){
final _that = this;
switch (_that) {
case _LinksState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Link>? owned,  News? news,  bool loading,  String? error,  bool demo,  bool creating,  Link? created,  String? createError,  String? deleting,  String? deleteError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinksState() when $default != null:
return $default(_that.owned,_that.news,_that.loading,_that.error,_that.demo,_that.creating,_that.created,_that.createError,_that.deleting,_that.deleteError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Link>? owned,  News? news,  bool loading,  String? error,  bool demo,  bool creating,  Link? created,  String? createError,  String? deleting,  String? deleteError)  $default,) {final _that = this;
switch (_that) {
case _LinksState():
return $default(_that.owned,_that.news,_that.loading,_that.error,_that.demo,_that.creating,_that.created,_that.createError,_that.deleting,_that.deleteError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Link>? owned,  News? news,  bool loading,  String? error,  bool demo,  bool creating,  Link? created,  String? createError,  String? deleting,  String? deleteError)?  $default,) {final _that = this;
switch (_that) {
case _LinksState() when $default != null:
return $default(_that.owned,_that.news,_that.loading,_that.error,_that.demo,_that.creating,_that.created,_that.createError,_that.deleting,_that.deleteError);case _:
  return null;

}
}

}

/// @nodoc


class _LinksState extends LinksState {
  const _LinksState({ List<Link>? owned, this.news, this.loading = false, this.error, this.demo = false, this.creating = false, this.created, this.createError, this.deleting, this.deleteError}): _owned = owned,super._();
  

/// Null until the first answer arrives.
 final  List<Link>? _owned;
/// Null until the first answer arrives.
@override List<Link>? get owned {
  final value = _owned;
  if (value == null) return null;
  if (_owned is EqualUnmodifiableListView) return _owned;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  News? news;
@override@JsonKey() final  bool loading;
@override final  String? error;
/// Looking around with sample data.
@override@JsonKey() final  bool demo;
@override@JsonKey() final  bool creating;
@override final  Link? created;
@override final  String? createError;
/// The link being deleted.
@override final  String? deleting;
@override final  String? deleteError;

/// Create a copy of LinksState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinksStateCopyWith<_LinksState> get copyWith => __$LinksStateCopyWithImpl<_LinksState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinksState&&const DeepCollectionEquality().equals(other.owned, _owned)&&(identical(other.news, news) || other.news == news)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.error, error) || other.error == error)&&(identical(other.demo, demo) || other.demo == demo)&&(identical(other.creating, creating) || other.creating == creating)&&(identical(other.created, created) || other.created == created)&&(identical(other.createError, createError) || other.createError == createError)&&(identical(other.deleting, deleting) || other.deleting == deleting)&&(identical(other.deleteError, deleteError) || other.deleteError == deleteError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_owned),news,loading,error,demo,creating,created,createError,deleting,deleteError);
}

@override
String toString() {
    return 'LinksState(owned: $owned, news: $news, loading: $loading, error: $error, demo: $demo, creating: $creating, created: $created, createError: $createError, deleting: $deleting, deleteError: $deleteError)';
}


}

/// @nodoc
abstract mixin class _$LinksStateCopyWith<$Res> implements $LinksStateCopyWith<$Res> {
  factory _$LinksStateCopyWith(_LinksState value, $Res Function(_LinksState) _then) = __$LinksStateCopyWithImpl;
@override @useResult
$Res call({
 List<Link>? owned, News? news, bool loading, String? error, bool demo, bool creating, Link? created, String? createError, String? deleting, String? deleteError
});


@override $NewsCopyWith<$Res>? get news;@override $LinkCopyWith<$Res>? get created;

}
/// @nodoc
class __$LinksStateCopyWithImpl<$Res>
    implements _$LinksStateCopyWith<$Res> {
  __$LinksStateCopyWithImpl(this._self, this._then);

  final _LinksState _self;
  final $Res Function(_LinksState) _then;

/// Create a copy of LinksState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? owned = freezed,Object? news = freezed,Object? loading = null,Object? error = freezed,Object? demo = null,Object? creating = null,Object? created = freezed,Object? createError = freezed,Object? deleting = freezed,Object? deleteError = freezed,}) {
  return _then(_LinksState(
owned: freezed == owned ? _self._owned : owned // ignore: cast_nullable_to_non_nullable
as List<Link>?,news: freezed == news ? _self.news : news // ignore: cast_nullable_to_non_nullable
as News?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,demo: null == demo ? _self.demo : demo // ignore: cast_nullable_to_non_nullable
as bool,creating: null == creating ? _self.creating : creating // ignore: cast_nullable_to_non_nullable
as bool,created: freezed == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as Link?,createError: freezed == createError ? _self.createError : createError // ignore: cast_nullable_to_non_nullable
as String?,deleting: freezed == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as String?,deleteError: freezed == deleteError ? _self.deleteError : deleteError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of LinksState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NewsCopyWith<$Res>? get news {
    if (_self.news == null) {
    return null;
  }

  return $NewsCopyWith<$Res>(_self.news!, (value) {
    return _then(_self.copyWith(news: value));
  });
}/// Create a copy of LinksState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LinkCopyWith<$Res>? get created {
    if (_self.created == null) {
    return null;
  }

  return $LinkCopyWith<$Res>(_self.created!, (value) {
    return _then(_self.copyWith(created: value));
  });
}
}

// dart format on
