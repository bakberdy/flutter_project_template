// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_password_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthPasswordEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthPasswordEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthPasswordEvent()';
}


}

/// @nodoc
class $AuthPasswordEventCopyWith<$Res>  {
$AuthPasswordEventCopyWith(AuthPasswordEvent _, $Res Function(AuthPasswordEvent) __);
}



/// @nodoc


class _Submitted implements AuthPasswordEvent {
  const _Submitted(this.credentials);
  

 final  PasswordCredentials credentials;

/// Create a copy of AuthPasswordEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmittedCopyWith<_Submitted> get copyWith => __$SubmittedCopyWithImpl<_Submitted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Submitted&&(identical(other.credentials, credentials) || other.credentials == credentials));
}


@override
int get hashCode {
    return Object.hash(runtimeType,credentials);
}

@override
String toString() {
    return 'AuthPasswordEvent.submitted(credentials: $credentials)';
}


}

/// @nodoc
abstract mixin class _$SubmittedCopyWith<$Res> implements $AuthPasswordEventCopyWith<$Res> {
  factory _$SubmittedCopyWith(_Submitted value, $Res Function(_Submitted) _then) = __$SubmittedCopyWithImpl;
@useResult
$Res call({
 PasswordCredentials credentials
});




}
/// @nodoc
class __$SubmittedCopyWithImpl<$Res>
    implements _$SubmittedCopyWith<$Res> {
  __$SubmittedCopyWithImpl(this._self, this._then);

  final _Submitted _self;
  final $Res Function(_Submitted) _then;

/// Create a copy of AuthPasswordEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? credentials = null,}) {
  return _then(_Submitted(
null == credentials ? _self.credentials : credentials // ignore: cast_nullable_to_non_nullable
as PasswordCredentials,
  ));
}


}

/// @nodoc


class _Edited implements AuthPasswordEvent {
  const _Edited();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Edited);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthPasswordEvent.edited()';
}


}




/// @nodoc
mixin _$AuthPasswordState {

 StateStatus get status;/// Set once the sign-in is accepted.
 SignInOutcome? get outcome;
/// Create a copy of AuthPasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthPasswordStateCopyWith<AuthPasswordState> get copyWith => _$AuthPasswordStateCopyWithImpl<AuthPasswordState>(this as AuthPasswordState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthPasswordState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthPasswordState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome));
}


@override
int get hashCode {
  final _this = this as AuthPasswordState;
  return Object.hash(runtimeType,_this.status,_this.outcome);
}

@override
String toString() {
  final _this = this as AuthPasswordState;
  return 'AuthPasswordState(status: ${_this.status}, outcome: ${_this.outcome})';
}


}

/// @nodoc
abstract mixin class $AuthPasswordStateCopyWith<$Res>  {
  factory $AuthPasswordStateCopyWith(AuthPasswordState value, $Res Function(AuthPasswordState) _then) = _$AuthPasswordStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, SignInOutcome? outcome
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$AuthPasswordStateCopyWithImpl<$Res>
    implements $AuthPasswordStateCopyWith<$Res> {
  _$AuthPasswordStateCopyWithImpl(this._self, this._then);

  final AuthPasswordState _self;
  final $Res Function(AuthPasswordState) _then;

/// Create a copy of AuthPasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? outcome = freezed,}) {
  return _then(AuthPasswordState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SignInOutcome?,
  ));
}
/// Create a copy of AuthPasswordState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}



/// @nodoc


class _AuthPasswordState implements AuthPasswordState {
  const _AuthPasswordState({this.status = const StateStatus.initial(), this.outcome});
  

@override@JsonKey() final  StateStatus status;
/// Set once the sign-in is accepted.
@override final  SignInOutcome? outcome;

/// Create a copy of AuthPasswordState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthPasswordStateCopyWith<_AuthPasswordState> get copyWith => __$AuthPasswordStateCopyWithImpl<_AuthPasswordState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthPasswordState&&(identical(other.status, status) || other.status == status)&&(identical(other.outcome, outcome) || other.outcome == outcome));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,outcome);
}

@override
String toString() {
    return 'AuthPasswordState(status: $status, outcome: $outcome)';
}


}

/// @nodoc
abstract mixin class _$AuthPasswordStateCopyWith<$Res> implements $AuthPasswordStateCopyWith<$Res> {
  factory _$AuthPasswordStateCopyWith(_AuthPasswordState value, $Res Function(_AuthPasswordState) _then) = __$AuthPasswordStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, SignInOutcome? outcome
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$AuthPasswordStateCopyWithImpl<$Res>
    implements _$AuthPasswordStateCopyWith<$Res> {
  __$AuthPasswordStateCopyWithImpl(this._self, this._then);

  final _AuthPasswordState _self;
  final $Res Function(_AuthPasswordState) _then;

/// Create a copy of AuthPasswordState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? outcome = freezed,}) {
  return _then(_AuthPasswordState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SignInOutcome?,
  ));
}

/// Create a copy of AuthPasswordState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

// dart format on
