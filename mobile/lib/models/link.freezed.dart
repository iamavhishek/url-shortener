// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'link.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Link {

 String get code; String get url; int get clicks; DateTime? get created;/// Clicks on each of the last 14 UTC days, oldest first.
 List<int> get daily;/// Taken down for breaking the rules, so it opens a warning instead.
 bool get blocked;/// Made up, for looking around.
@JsonKey(includeFromJson: false, includeToJson: false) bool get sample;
/// Create a copy of Link
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkCopyWith<Link> get copyWith => _$LinkCopyWithImpl<Link>(this as Link, _$identity);

  /// Serializes this Link to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Link;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Link&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.clicks, _this.clicks) || other.clicks == _this.clicks)&&(identical(other.created, _this.created) || other.created == _this.created)&&const DeepCollectionEquality().equals(other.daily, _this.daily)&&(identical(other.blocked, _this.blocked) || other.blocked == _this.blocked)&&(identical(other.sample, _this.sample) || other.sample == _this.sample));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Link;
  return Object.hash(runtimeType,_this.code,_this.url,_this.clicks,_this.created,const DeepCollectionEquality().hash(_this.daily),_this.blocked,_this.sample);
}

@override
String toString() {
  final _this = this as Link;
  return 'Link(code: ${_this.code}, url: ${_this.url}, clicks: ${_this.clicks}, created: ${_this.created}, daily: ${_this.daily}, blocked: ${_this.blocked}, sample: ${_this.sample})';
}


}

/// @nodoc
abstract mixin class $LinkCopyWith<$Res>  {
  factory $LinkCopyWith(Link value, $Res Function(Link) _then) = _$LinkCopyWithImpl;
@useResult
$Res call({
 String code, String url, int clicks, DateTime? created, List<int> daily, bool blocked,@JsonKey(includeFromJson: false, includeToJson: false) bool sample
});




}
/// @nodoc
class _$LinkCopyWithImpl<$Res>
    implements $LinkCopyWith<$Res> {
  _$LinkCopyWithImpl(this._self, this._then);

  final Link _self;
  final $Res Function(Link) _then;

/// Create a copy of Link
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? url = null,Object? clicks = null,Object? created = freezed,Object? daily = null,Object? blocked = null,Object? sample = null,}) {
  return _then(Link(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,clicks: null == clicks ? _self.clicks : clicks // ignore: cast_nullable_to_non_nullable
as int,created: freezed == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as DateTime?,daily: null == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as List<int>,blocked: null == blocked ? _self.blocked : blocked // ignore: cast_nullable_to_non_nullable
as bool,sample: null == sample ? _self.sample : sample // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Link].
extension LinkPatterns on Link {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Link value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Link() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Link value)  $default,){
final _that = this;
switch (_that) {
case _Link():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Link value)?  $default,){
final _that = this;
switch (_that) {
case _Link() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String url,  int clicks,  DateTime? created,  List<int> daily,  bool blocked, @JsonKey(includeFromJson: false, includeToJson: false)  bool sample)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Link() when $default != null:
return $default(_that.code,_that.url,_that.clicks,_that.created,_that.daily,_that.blocked,_that.sample);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String url,  int clicks,  DateTime? created,  List<int> daily,  bool blocked, @JsonKey(includeFromJson: false, includeToJson: false)  bool sample)  $default,) {final _that = this;
switch (_that) {
case _Link():
return $default(_that.code,_that.url,_that.clicks,_that.created,_that.daily,_that.blocked,_that.sample);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String url,  int clicks,  DateTime? created,  List<int> daily,  bool blocked, @JsonKey(includeFromJson: false, includeToJson: false)  bool sample)?  $default,) {final _that = this;
switch (_that) {
case _Link() when $default != null:
return $default(_that.code,_that.url,_that.clicks,_that.created,_that.daily,_that.blocked,_that.sample);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Link implements Link {
  const _Link({required this.code, required this.url, required this.clicks, this.created,  List<int> daily = const <int>[], this.blocked = false, @JsonKey(includeFromJson: false, includeToJson: false) this.sample = false}): _daily = daily;
  factory _Link.fromJson(Map<String, dynamic> json) => _$LinkFromJson(json);

@override final  String code;
@override final  String url;
@override final  int clicks;
@override final  DateTime? created;
/// Clicks on each of the last 14 UTC days, oldest first.
 final  List<int> _daily;
/// Clicks on each of the last 14 UTC days, oldest first.
@override@JsonKey() List<int> get daily {
  if (_daily is EqualUnmodifiableListView) return _daily;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daily);
}

/// Taken down for breaking the rules, so it opens a warning instead.
@override@JsonKey() final  bool blocked;
/// Made up, for looking around.
@override@JsonKey(includeFromJson: false, includeToJson: false) final  bool sample;

/// Create a copy of Link
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkCopyWith<_Link> get copyWith => __$LinkCopyWithImpl<_Link>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Link&&(identical(other.code, code) || other.code == code)&&(identical(other.url, url) || other.url == url)&&(identical(other.clicks, clicks) || other.clicks == clicks)&&(identical(other.created, created) || other.created == created)&&const DeepCollectionEquality().equals(other.daily, _daily)&&(identical(other.blocked, blocked) || other.blocked == blocked)&&(identical(other.sample, sample) || other.sample == sample));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,url,clicks,created,const DeepCollectionEquality().hash(_daily),blocked,sample);
}

@override
String toString() {
    return 'Link(code: $code, url: $url, clicks: $clicks, created: $created, daily: $daily, blocked: $blocked, sample: $sample)';
}


}

/// @nodoc
abstract mixin class _$LinkCopyWith<$Res> implements $LinkCopyWith<$Res> {
  factory _$LinkCopyWith(_Link value, $Res Function(_Link) _then) = __$LinkCopyWithImpl;
@override @useResult
$Res call({
 String code, String url, int clicks, DateTime? created, List<int> daily, bool blocked,@JsonKey(includeFromJson: false, includeToJson: false) bool sample
});




}
/// @nodoc
class __$LinkCopyWithImpl<$Res>
    implements _$LinkCopyWith<$Res> {
  __$LinkCopyWithImpl(this._self, this._then);

  final _Link _self;
  final $Res Function(_Link) _then;

/// Create a copy of Link
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? url = null,Object? clicks = null,Object? created = freezed,Object? daily = null,Object? blocked = null,Object? sample = null,}) {
  return _then(_Link(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,clicks: null == clicks ? _self.clicks : clicks // ignore: cast_nullable_to_non_nullable
as int,created: freezed == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as DateTime?,daily: null == daily ? _self._daily : daily // ignore: cast_nullable_to_non_nullable
as List<int>,blocked: null == blocked ? _self.blocked : blocked // ignore: cast_nullable_to_non_nullable
as bool,sample: null == sample ? _self.sample : sample // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
