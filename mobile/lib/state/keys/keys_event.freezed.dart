// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'keys_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$KeysEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KeysEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'KeysEvent()';
}


}

/// @nodoc
class $KeysEventCopyWith<$Res>  {
$KeysEventCopyWith(KeysEvent _, $Res Function(KeysEvent) __);
}


/// Adds pattern-matching-related methods to [KeysEvent].
extension KeysEventPatterns on KeysEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( KeysLoad value)?  load,TResult Function( KeysCreate value)?  create,TResult Function( KeysDelete value)?  delete,TResult Function( KeysCleared value)?  cleared,required TResult orElse(),}){
final _that = this;
switch (_that) {
case KeysLoad() when load != null:
return load(_that);case KeysCreate() when create != null:
return create(_that);case KeysDelete() when delete != null:
return delete(_that);case KeysCleared() when cleared != null:
return cleared(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( KeysLoad value)  load,required TResult Function( KeysCreate value)  create,required TResult Function( KeysDelete value)  delete,required TResult Function( KeysCleared value)  cleared,}){
final _that = this;
switch (_that) {
case KeysLoad():
return load(_that);case KeysCreate():
return create(_that);case KeysDelete():
return delete(_that);case KeysCleared():
return cleared(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( KeysLoad value)?  load,TResult? Function( KeysCreate value)?  create,TResult? Function( KeysDelete value)?  delete,TResult? Function( KeysCleared value)?  cleared,}){
final _that = this;
switch (_that) {
case KeysLoad() when load != null:
return load(_that);case KeysCreate() when create != null:
return create(_that);case KeysDelete() when delete != null:
return delete(_that);case KeysCleared() when cleared != null:
return cleared(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function( KeyKind kind,  String name,  Access access)?  create,TResult Function( int id)?  delete,TResult Function()?  cleared,required TResult orElse(),}) {final _that = this;
switch (_that) {
case KeysLoad() when load != null:
return load();case KeysCreate() when create != null:
return create(_that.kind,_that.name,_that.access);case KeysDelete() when delete != null:
return delete(_that.id);case KeysCleared() when cleared != null:
return cleared();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function( KeyKind kind,  String name,  Access access)  create,required TResult Function( int id)  delete,required TResult Function()  cleared,}) {final _that = this;
switch (_that) {
case KeysLoad():
return load();case KeysCreate():
return create(_that.kind,_that.name,_that.access);case KeysDelete():
return delete(_that.id);case KeysCleared():
return cleared();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function( KeyKind kind,  String name,  Access access)?  create,TResult? Function( int id)?  delete,TResult? Function()?  cleared,}) {final _that = this;
switch (_that) {
case KeysLoad() when load != null:
return load();case KeysCreate() when create != null:
return create(_that.kind,_that.name,_that.access);case KeysDelete() when delete != null:
return delete(_that.id);case KeysCleared() when cleared != null:
return cleared();case _:
  return null;

}
}

}

/// @nodoc


class KeysLoad implements KeysEvent {
  const KeysLoad();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KeysLoad);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'KeysEvent.load()';
}


}




/// @nodoc


class KeysCreate implements KeysEvent {
  const KeysCreate(this.kind, this.name, this.access);
  

 final  KeyKind kind;
 final  String name;
 final  Access access;

/// Create a copy of KeysEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeysCreateCopyWith<KeysCreate> get copyWith => _$KeysCreateCopyWithImpl<KeysCreate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KeysCreate&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.name, name) || other.name == name)&&(identical(other.access, access) || other.access == access));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,name,access);
}

@override
String toString() {
    return 'KeysEvent.create(kind: $kind, name: $name, access: $access)';
}


}

/// @nodoc
abstract mixin class $KeysCreateCopyWith<$Res> implements $KeysEventCopyWith<$Res> {
  factory $KeysCreateCopyWith(KeysCreate value, $Res Function(KeysCreate) _then) = _$KeysCreateCopyWithImpl;
@useResult
$Res call({
 KeyKind kind, String name, Access access
});




}
/// @nodoc
class _$KeysCreateCopyWithImpl<$Res>
    implements $KeysCreateCopyWith<$Res> {
  _$KeysCreateCopyWithImpl(this._self, this._then);

  final KeysCreate _self;
  final $Res Function(KeysCreate) _then;

/// Create a copy of KeysEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? name = null,Object? access = null,}) {
  return _then(KeysCreate(
null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as KeyKind,null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,null == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as Access,
  ));
}


}

/// @nodoc


class KeysDelete implements KeysEvent {
  const KeysDelete(this.id);
  

 final  int id;

/// Create a copy of KeysEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeysDeleteCopyWith<KeysDelete> get copyWith => _$KeysDeleteCopyWithImpl<KeysDelete>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KeysDelete&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'KeysEvent.delete(id: $id)';
}


}

/// @nodoc
abstract mixin class $KeysDeleteCopyWith<$Res> implements $KeysEventCopyWith<$Res> {
  factory $KeysDeleteCopyWith(KeysDelete value, $Res Function(KeysDelete) _then) = _$KeysDeleteCopyWithImpl;
@useResult
$Res call({
 int id
});




}
/// @nodoc
class _$KeysDeleteCopyWithImpl<$Res>
    implements $KeysDeleteCopyWith<$Res> {
  _$KeysDeleteCopyWithImpl(this._self, this._then);

  final KeysDelete _self;
  final $Res Function(KeysDelete) _then;

/// Create a copy of KeysEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(KeysDelete(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class KeysCleared implements KeysEvent {
  const KeysCleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KeysCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'KeysEvent.cleared()';
}


}




// dart format on
