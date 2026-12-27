// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $SessionEventCopyWith<$Res>  {
$SessionEventCopyWith(SessionEvent _, $Res Function(SessionEvent) __);
}


/// Adds pattern-matching-related methods to [SessionEvent].
extension SessionEventPatterns on SessionEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SessionStarted value)?  started,TResult Function( SessionLogIn value)?  logIn,TResult Function( SessionRegister value)?  register,TResult Function( SessionLogOut value)?  logOut,TResult Function( SessionAccountChanged value)?  accountChanged,TResult Function( SessionExpired value)?  expired,TResult Function( SessionErrorCleared value)?  errorCleared,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SessionStarted() when started != null:
return started(_that);case SessionLogIn() when logIn != null:
return logIn(_that);case SessionRegister() when register != null:
return register(_that);case SessionLogOut() when logOut != null:
return logOut(_that);case SessionAccountChanged() when accountChanged != null:
return accountChanged(_that);case SessionExpired() when expired != null:
return expired(_that);case SessionErrorCleared() when errorCleared != null:
return errorCleared(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SessionStarted value)  started,required TResult Function( SessionLogIn value)  logIn,required TResult Function( SessionRegister value)  register,required TResult Function( SessionLogOut value)  logOut,required TResult Function( SessionAccountChanged value)  accountChanged,required TResult Function( SessionExpired value)  expired,required TResult Function( SessionErrorCleared value)  errorCleared,}){
final _that = this;
switch (_that) {
case SessionStarted():
return started(_that);case SessionLogIn():
return logIn(_that);case SessionRegister():
return register(_that);case SessionLogOut():
return logOut(_that);case SessionAccountChanged():
return accountChanged(_that);case SessionExpired():
return expired(_that);case SessionErrorCleared():
return errorCleared(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SessionStarted value)?  started,TResult? Function( SessionLogIn value)?  logIn,TResult? Function( SessionRegister value)?  register,TResult? Function( SessionLogOut value)?  logOut,TResult? Function( SessionAccountChanged value)?  accountChanged,TResult? Function( SessionExpired value)?  expired,TResult? Function( SessionErrorCleared value)?  errorCleared,}){
final _that = this;
switch (_that) {
case SessionStarted() when started != null:
return started(_that);case SessionLogIn() when logIn != null:
return logIn(_that);case SessionRegister() when register != null:
return register(_that);case SessionLogOut() when logOut != null:
return logOut(_that);case SessionAccountChanged() when accountChanged != null:
return accountChanged(_that);case SessionExpired() when expired != null:
return expired(_that);case SessionErrorCleared() when errorCleared != null:
return errorCleared(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function( String email,  String password)?  logIn,TResult Function( String firstName,  String lastName,  String email,  String phone,  String password)?  register,TResult Function()?  logOut,TResult Function( Account account)?  accountChanged,TResult Function()?  expired,TResult Function()?  errorCleared,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SessionStarted() when started != null:
return started();case SessionLogIn() when logIn != null:
return logIn(_that.email,_that.password);case SessionRegister() when register != null:
return register(_that.firstName,_that.lastName,_that.email,_that.phone,_that.password);case SessionLogOut() when logOut != null:
return logOut();case SessionAccountChanged() when accountChanged != null:
return accountChanged(_that.account);case SessionExpired() when expired != null:
return expired();case SessionErrorCleared() when errorCleared != null:
return errorCleared();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function( String email,  String password)  logIn,required TResult Function( String firstName,  String lastName,  String email,  String phone,  String password)  register,required TResult Function()  logOut,required TResult Function( Account account)  accountChanged,required TResult Function()  expired,required TResult Function()  errorCleared,}) {final _that = this;
switch (_that) {
case SessionStarted():
return started();case SessionLogIn():
return logIn(_that.email,_that.password);case SessionRegister():
return register(_that.firstName,_that.lastName,_that.email,_that.phone,_that.password);case SessionLogOut():
return logOut();case SessionAccountChanged():
return accountChanged(_that.account);case SessionExpired():
return expired();case SessionErrorCleared():
return errorCleared();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function( String email,  String password)?  logIn,TResult? Function( String firstName,  String lastName,  String email,  String phone,  String password)?  register,TResult? Function()?  logOut,TResult? Function( Account account)?  accountChanged,TResult? Function()?  expired,TResult? Function()?  errorCleared,}) {final _that = this;
switch (_that) {
case SessionStarted() when started != null:
return started();case SessionLogIn() when logIn != null:
return logIn(_that.email,_that.password);case SessionRegister() when register != null:
return register(_that.firstName,_that.lastName,_that.email,_that.phone,_that.password);case SessionLogOut() when logOut != null:
return logOut();case SessionAccountChanged() when accountChanged != null:
return accountChanged(_that.account);case SessionExpired() when expired != null:
return expired();case SessionErrorCleared() when errorCleared != null:
return errorCleared();case _:
  return null;

}
}

}

/// @nodoc


class SessionStarted implements SessionEvent {
  const SessionStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionStarted);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class SessionLogIn implements SessionEvent {
  const SessionLogIn(this.email, this.password);
  

 final  String email;
 final  String password;

/// Create a copy of SessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionLogInCopyWith<SessionLogIn> get copyWith => _$SessionLogInCopyWithImpl<SessionLogIn>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionLogIn&&(identical(other.email, email) || other.email == email)&&(identical(other.password, password) || other.password == password));
}


@override
int get hashCode {
    return Object.hash(runtimeType,email,password);
}



}

/// @nodoc
abstract mixin class $SessionLogInCopyWith<$Res> implements $SessionEventCopyWith<$Res> {
  factory $SessionLogInCopyWith(SessionLogIn value, $Res Function(SessionLogIn) _then) = _$SessionLogInCopyWithImpl;
@useResult
$Res call({
 String email, String password
});




}
/// @nodoc
class _$SessionLogInCopyWithImpl<$Res>
    implements $SessionLogInCopyWith<$Res> {
  _$SessionLogInCopyWithImpl(this._self, this._then);

  final SessionLogIn _self;
  final $Res Function(SessionLogIn) _then;

/// Create a copy of SessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? email = null,Object? password = null,}) {
  return _then(SessionLogIn(
null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SessionRegister implements SessionEvent {
  const SessionRegister({required this.firstName, required this.lastName, required this.email, required this.phone, required this.password});
  

 final  String firstName;
 final  String lastName;
 final  String email;
 final  String phone;
 final  String password;

/// Create a copy of SessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionRegisterCopyWith<SessionRegister> get copyWith => _$SessionRegisterCopyWithImpl<SessionRegister>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionRegister&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.password, password) || other.password == password));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstName,lastName,email,phone,password);
}



}

/// @nodoc
abstract mixin class $SessionRegisterCopyWith<$Res> implements $SessionEventCopyWith<$Res> {
  factory $SessionRegisterCopyWith(SessionRegister value, $Res Function(SessionRegister) _then) = _$SessionRegisterCopyWithImpl;
@useResult
$Res call({
 String firstName, String lastName, String email, String phone, String password
});




}
/// @nodoc
class _$SessionRegisterCopyWithImpl<$Res>
    implements $SessionRegisterCopyWith<$Res> {
  _$SessionRegisterCopyWithImpl(this._self, this._then);

  final SessionRegister _self;
  final $Res Function(SessionRegister) _then;

/// Create a copy of SessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? lastName = null,Object? email = null,Object? phone = null,Object? password = null,}) {
  return _then(SessionRegister(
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


class SessionLogOut implements SessionEvent {
  const SessionLogOut();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionLogOut);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class SessionAccountChanged implements SessionEvent {
  const SessionAccountChanged(this.account);
  

 final  Account account;

/// Create a copy of SessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionAccountChangedCopyWith<SessionAccountChanged> get copyWith => _$SessionAccountChangedCopyWithImpl<SessionAccountChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionAccountChanged&&(identical(other.account, account) || other.account == account));
}


@override
int get hashCode {
    return Object.hash(runtimeType,account);
}



}

/// @nodoc
abstract mixin class $SessionAccountChangedCopyWith<$Res> implements $SessionEventCopyWith<$Res> {
  factory $SessionAccountChangedCopyWith(SessionAccountChanged value, $Res Function(SessionAccountChanged) _then) = _$SessionAccountChangedCopyWithImpl;
@useResult
$Res call({
 Account account
});


$AccountCopyWith<$Res> get account;

}
/// @nodoc
class _$SessionAccountChangedCopyWithImpl<$Res>
    implements $SessionAccountChangedCopyWith<$Res> {
  _$SessionAccountChangedCopyWithImpl(this._self, this._then);

  final SessionAccountChanged _self;
  final $Res Function(SessionAccountChanged) _then;

/// Create a copy of SessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? account = null,}) {
  return _then(SessionAccountChanged(
null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as Account,
  ));
}

/// Create a copy of SessionEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountCopyWith<$Res> get account {
  
  return $AccountCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}

/// @nodoc


class SessionExpired implements SessionEvent {
  const SessionExpired();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionExpired);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class SessionErrorCleared implements SessionEvent {
  const SessionErrorCleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionErrorCleared);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
