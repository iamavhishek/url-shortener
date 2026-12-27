// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'links_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LinksEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LinksEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LinksEvent()';
}


}

/// @nodoc
class $LinksEventCopyWith<$Res>  {
$LinksEventCopyWith(LinksEvent _, $Res Function(LinksEvent) __);
}


/// Adds pattern-matching-related methods to [LinksEvent].
extension LinksEventPatterns on LinksEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LinksLoad value)?  load,TResult Function( LinksCreate value)?  create,TResult Function( LinksCleared value)?  cleared,TResult Function( LinksDelete value)?  delete,TResult Function( LinksDemo value)?  demo,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LinksLoad() when load != null:
return load(_that);case LinksCreate() when create != null:
return create(_that);case LinksCleared() when cleared != null:
return cleared(_that);case LinksDelete() when delete != null:
return delete(_that);case LinksDemo() when demo != null:
return demo(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LinksLoad value)  load,required TResult Function( LinksCreate value)  create,required TResult Function( LinksCleared value)  cleared,required TResult Function( LinksDelete value)  delete,required TResult Function( LinksDemo value)  demo,}){
final _that = this;
switch (_that) {
case LinksLoad():
return load(_that);case LinksCreate():
return create(_that);case LinksCleared():
return cleared(_that);case LinksDelete():
return delete(_that);case LinksDemo():
return demo(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LinksLoad value)?  load,TResult? Function( LinksCreate value)?  create,TResult? Function( LinksCleared value)?  cleared,TResult? Function( LinksDelete value)?  delete,TResult? Function( LinksDemo value)?  demo,}){
final _that = this;
switch (_that) {
case LinksLoad() when load != null:
return load(_that);case LinksCreate() when create != null:
return create(_that);case LinksCleared() when cleared != null:
return cleared(_that);case LinksDelete() when delete != null:
return delete(_that);case LinksDemo() when demo != null:
return demo(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function( String url,  String alias)?  create,TResult Function()?  cleared,TResult Function( String code)?  delete,TResult Function( bool on)?  demo,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LinksLoad() when load != null:
return load();case LinksCreate() when create != null:
return create(_that.url,_that.alias);case LinksCleared() when cleared != null:
return cleared();case LinksDelete() when delete != null:
return delete(_that.code);case LinksDemo() when demo != null:
return demo(_that.on);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function( String url,  String alias)  create,required TResult Function()  cleared,required TResult Function( String code)  delete,required TResult Function( bool on)  demo,}) {final _that = this;
switch (_that) {
case LinksLoad():
return load();case LinksCreate():
return create(_that.url,_that.alias);case LinksCleared():
return cleared();case LinksDelete():
return delete(_that.code);case LinksDemo():
return demo(_that.on);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function( String url,  String alias)?  create,TResult? Function()?  cleared,TResult? Function( String code)?  delete,TResult? Function( bool on)?  demo,}) {final _that = this;
switch (_that) {
case LinksLoad() when load != null:
return load();case LinksCreate() when create != null:
return create(_that.url,_that.alias);case LinksCleared() when cleared != null:
return cleared();case LinksDelete() when delete != null:
return delete(_that.code);case LinksDemo() when demo != null:
return demo(_that.on);case _:
  return null;

}
}

}

/// @nodoc


class LinksLoad implements LinksEvent {
  const LinksLoad();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LinksLoad);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LinksEvent.load()';
}


}




/// @nodoc


class LinksCreate implements LinksEvent {
  const LinksCreate(this.url, this.alias);
  

 final  String url;
 final  String alias;

/// Create a copy of LinksEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinksCreateCopyWith<LinksCreate> get copyWith => _$LinksCreateCopyWithImpl<LinksCreate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LinksCreate&&(identical(other.url, url) || other.url == url)&&(identical(other.alias, alias) || other.alias == alias));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,alias);
}

@override
String toString() {
    return 'LinksEvent.create(url: $url, alias: $alias)';
}


}

/// @nodoc
abstract mixin class $LinksCreateCopyWith<$Res> implements $LinksEventCopyWith<$Res> {
  factory $LinksCreateCopyWith(LinksCreate value, $Res Function(LinksCreate) _then) = _$LinksCreateCopyWithImpl;
@useResult
$Res call({
 String url, String alias
});




}
/// @nodoc
class _$LinksCreateCopyWithImpl<$Res>
    implements $LinksCreateCopyWith<$Res> {
  _$LinksCreateCopyWithImpl(this._self, this._then);

  final LinksCreate _self;
  final $Res Function(LinksCreate) _then;

/// Create a copy of LinksEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? url = null,Object? alias = null,}) {
  return _then(LinksCreate(
null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,null == alias ? _self.alias : alias // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LinksCleared implements LinksEvent {
  const LinksCleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LinksCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LinksEvent.cleared()';
}


}




/// @nodoc


class LinksDelete implements LinksEvent {
  const LinksDelete(this.code);
  

 final  String code;

/// Create a copy of LinksEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinksDeleteCopyWith<LinksDelete> get copyWith => _$LinksDeleteCopyWithImpl<LinksDelete>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LinksDelete&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'LinksEvent.delete(code: $code)';
}


}

/// @nodoc
abstract mixin class $LinksDeleteCopyWith<$Res> implements $LinksEventCopyWith<$Res> {
  factory $LinksDeleteCopyWith(LinksDelete value, $Res Function(LinksDelete) _then) = _$LinksDeleteCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$LinksDeleteCopyWithImpl<$Res>
    implements $LinksDeleteCopyWith<$Res> {
  _$LinksDeleteCopyWithImpl(this._self, this._then);

  final LinksDelete _self;
  final $Res Function(LinksDelete) _then;

/// Create a copy of LinksEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(LinksDelete(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LinksDemo implements LinksEvent {
  const LinksDemo(this.on);
  

 final  bool on;

/// Create a copy of LinksEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinksDemoCopyWith<LinksDemo> get copyWith => _$LinksDemoCopyWithImpl<LinksDemo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LinksDemo&&(identical(other.on, on) || other.on == on));
}


@override
int get hashCode {
    return Object.hash(runtimeType,on);
}

@override
String toString() {
    return 'LinksEvent.demo(on: $on)';
}


}

/// @nodoc
abstract mixin class $LinksDemoCopyWith<$Res> implements $LinksEventCopyWith<$Res> {
  factory $LinksDemoCopyWith(LinksDemo value, $Res Function(LinksDemo) _then) = _$LinksDemoCopyWithImpl;
@useResult
$Res call({
 bool on
});




}
/// @nodoc
class _$LinksDemoCopyWithImpl<$Res>
    implements $LinksDemoCopyWith<$Res> {
  _$LinksDemoCopyWithImpl(this._self, this._then);

  final LinksDemo _self;
  final $Res Function(LinksDemo) _then;

/// Create a copy of LinksEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? on = null,}) {
  return _then(LinksDemo(
null == on ? _self.on : on // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
