// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SettingsEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $SettingsEventCopyWith<$Res>  {
$SettingsEventCopyWith(SettingsEvent _, $Res Function(SettingsEvent) __);
}


/// Adds pattern-matching-related methods to [SettingsEvent].
extension SettingsEventPatterns on SettingsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SettingsProfile value)?  profile,TResult Function( SettingsPassword value)?  password,TResult Function( SettingsEnable value)?  enable,TResult Function( SettingsCleared value)?  cleared,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SettingsProfile() when profile != null:
return profile(_that);case SettingsPassword() when password != null:
return password(_that);case SettingsEnable() when enable != null:
return enable(_that);case SettingsCleared() when cleared != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SettingsProfile value)  profile,required TResult Function( SettingsPassword value)  password,required TResult Function( SettingsEnable value)  enable,required TResult Function( SettingsCleared value)  cleared,}){
final _that = this;
switch (_that) {
case SettingsProfile():
return profile(_that);case SettingsPassword():
return password(_that);case SettingsEnable():
return enable(_that);case SettingsCleared():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SettingsProfile value)?  profile,TResult? Function( SettingsPassword value)?  password,TResult? Function( SettingsEnable value)?  enable,TResult? Function( SettingsCleared value)?  cleared,}){
final _that = this;
switch (_that) {
case SettingsProfile() when profile != null:
return profile(_that);case SettingsPassword() when password != null:
return password(_that);case SettingsEnable() when enable != null:
return enable(_that);case SettingsCleared() when cleared != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String firstName,  String lastName,  String email,  String phone,  String password)?  profile,TResult Function( String current,  String next)?  password,TResult Function( KeyKind kind,  bool on)?  enable,TResult Function()?  cleared,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SettingsProfile() when profile != null:
return profile(_that.firstName,_that.lastName,_that.email,_that.phone,_that.password);case SettingsPassword() when password != null:
return password(_that.current,_that.next);case SettingsEnable() when enable != null:
return enable(_that.kind,_that.on);case SettingsCleared() when cleared != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String firstName,  String lastName,  String email,  String phone,  String password)  profile,required TResult Function( String current,  String next)  password,required TResult Function( KeyKind kind,  bool on)  enable,required TResult Function()  cleared,}) {final _that = this;
switch (_that) {
case SettingsProfile():
return profile(_that.firstName,_that.lastName,_that.email,_that.phone,_that.password);case SettingsPassword():
return password(_that.current,_that.next);case SettingsEnable():
return enable(_that.kind,_that.on);case SettingsCleared():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String firstName,  String lastName,  String email,  String phone,  String password)?  profile,TResult? Function( String current,  String next)?  password,TResult? Function( KeyKind kind,  bool on)?  enable,TResult? Function()?  cleared,}) {final _that = this;
switch (_that) {
case SettingsProfile() when profile != null:
return profile(_that.firstName,_that.lastName,_that.email,_that.phone,_that.password);case SettingsPassword() when password != null:
return password(_that.current,_that.next);case SettingsEnable() when enable != null:
return enable(_that.kind,_that.on);case SettingsCleared() when cleared != null:
return cleared();case _:
  return null;

}
}

}

/// @nodoc


class SettingsProfile implements SettingsEvent {
  const SettingsProfile({required this.firstName, required this.lastName, required this.email, required this.phone, required this.password});
  

 final  String firstName;
 final  String lastName;
 final  String email;
 final  String phone;
/// The current one, needed only for a new email.
 final  String password;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsProfileCopyWith<SettingsProfile> get copyWith => _$SettingsProfileCopyWithImpl<SettingsProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsProfile&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.password, password) || other.password == password));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstName,lastName,email,phone,password);
}



}

/// @nodoc
abstract mixin class $SettingsProfileCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory $SettingsProfileCopyWith(SettingsProfile value, $Res Function(SettingsProfile) _then) = _$SettingsProfileCopyWithImpl;
@useResult
$Res call({
 String firstName, String lastName, String email, String phone, String password
});




}
/// @nodoc
class _$SettingsProfileCopyWithImpl<$Res>
    implements $SettingsProfileCopyWith<$Res> {
  _$SettingsProfileCopyWithImpl(this._self, this._then);

  final SettingsProfile _self;
  final $Res Function(SettingsProfile) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? lastName = null,Object? email = null,Object? phone = null,Object? password = null,}) {
  return _then(SettingsProfile(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SettingsPassword implements SettingsEvent {
  const SettingsPassword(this.current, this.next);
  

 final  String current;
 final  String next;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsPasswordCopyWith<SettingsPassword> get copyWith => _$SettingsPasswordCopyWithImpl<SettingsPassword>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsPassword&&(identical(other.current, current) || other.current == current)&&(identical(other.next, next) || other.next == next));
}


@override
int get hashCode {
    return Object.hash(runtimeType,current,next);
}



}

/// @nodoc
abstract mixin class $SettingsPasswordCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory $SettingsPasswordCopyWith(SettingsPassword value, $Res Function(SettingsPassword) _then) = _$SettingsPasswordCopyWithImpl;
@useResult
$Res call({
 String current, String next
});




}
/// @nodoc
class _$SettingsPasswordCopyWithImpl<$Res>
    implements $SettingsPasswordCopyWith<$Res> {
  _$SettingsPasswordCopyWithImpl(this._self, this._then);

  final SettingsPassword _self;
  final $Res Function(SettingsPassword) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? current = null,Object? next = null,}) {
  return _then(SettingsPassword(
null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String,null == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SettingsEnable implements SettingsEvent {
  const SettingsEnable(this.kind, this.on);
  

 final  KeyKind kind;
 final  bool on;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsEnableCopyWith<SettingsEnable> get copyWith => _$SettingsEnableCopyWithImpl<SettingsEnable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsEnable&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.on, on) || other.on == on));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,on);
}



}

/// @nodoc
abstract mixin class $SettingsEnableCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory $SettingsEnableCopyWith(SettingsEnable value, $Res Function(SettingsEnable) _then) = _$SettingsEnableCopyWithImpl;
@useResult
$Res call({
 KeyKind kind, bool on
});




}
/// @nodoc
class _$SettingsEnableCopyWithImpl<$Res>
    implements $SettingsEnableCopyWith<$Res> {
  _$SettingsEnableCopyWithImpl(this._self, this._then);

  final SettingsEnable _self;
  final $Res Function(SettingsEnable) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? on = null,}) {
  return _then(SettingsEnable(
null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as KeyKind,null == on ? _self.on : on // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SettingsCleared implements SettingsEvent {
  const SettingsCleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsCleared);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
