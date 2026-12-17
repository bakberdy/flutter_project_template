// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_phone_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthPhoneEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthPhoneEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthPhoneEvent()';
}


}

/// @nodoc
class $AuthPhoneEventCopyWith<$Res>  {
$AuthPhoneEventCopyWith(AuthPhoneEvent _, $Res Function(AuthPhoneEvent) __);
}



/// @nodoc


class _Submitted implements AuthPhoneEvent {
  const _Submitted(this.phone);
  

 final  PhoneNumber phone;

/// Create a copy of AuthPhoneEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmittedCopyWith<_Submitted> get copyWith => __$SubmittedCopyWithImpl<_Submitted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Submitted&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phone);
}

@override
String toString() {
    return 'AuthPhoneEvent.submitted(phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$SubmittedCopyWith<$Res> implements $AuthPhoneEventCopyWith<$Res> {
  factory _$SubmittedCopyWith(_Submitted value, $Res Function(_Submitted) _then) = __$SubmittedCopyWithImpl;
@useResult
$Res call({
 PhoneNumber phone
});




}
/// @nodoc
class __$SubmittedCopyWithImpl<$Res>
    implements _$SubmittedCopyWith<$Res> {
  __$SubmittedCopyWithImpl(this._self, this._then);

  final _Submitted _self;
  final $Res Function(_Submitted) _then;

/// Create a copy of AuthPhoneEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? phone = null,}) {
  return _then(_Submitted(
null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber,
  ));
}


}

/// @nodoc


class _Edited implements AuthPhoneEvent {
  const _Edited();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Edited);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthPhoneEvent.edited()';
}


}




/// @nodoc


class _CodeStepClosed implements AuthPhoneEvent {
  const _CodeStepClosed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeStepClosed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthPhoneEvent.codeStepClosed()';
}


}




/// @nodoc
mixin _$AuthPhoneState {

 StateStatus get status;/// The number of the last sent code.
 PhoneNumber? get phone;/// The last sent code; a new value opens the code step.
 SmsCodeRequest? get request;
/// Create a copy of AuthPhoneState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthPhoneStateCopyWith<AuthPhoneState> get copyWith => _$AuthPhoneStateCopyWithImpl<AuthPhoneState>(this as AuthPhoneState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthPhoneState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthPhoneState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.request, _this.request) || other.request == _this.request));
}


@override
int get hashCode {
  final _this = this as AuthPhoneState;
  return Object.hash(runtimeType,_this.status,_this.phone,_this.request);
}

@override
String toString() {
  final _this = this as AuthPhoneState;
  return 'AuthPhoneState(status: ${_this.status}, phone: ${_this.phone}, request: ${_this.request})';
}


}

/// @nodoc
abstract mixin class $AuthPhoneStateCopyWith<$Res>  {
  factory $AuthPhoneStateCopyWith(AuthPhoneState value, $Res Function(AuthPhoneState) _then) = _$AuthPhoneStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, PhoneNumber? phone, SmsCodeRequest? request
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$AuthPhoneStateCopyWithImpl<$Res>
    implements $AuthPhoneStateCopyWith<$Res> {
  _$AuthPhoneStateCopyWithImpl(this._self, this._then);

  final AuthPhoneState _self;
  final $Res Function(AuthPhoneState) _then;

/// Create a copy of AuthPhoneState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? phone = freezed,Object? request = freezed,}) {
  return _then(AuthPhoneState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber?,request: freezed == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as SmsCodeRequest?,
  ));
}
/// Create a copy of AuthPhoneState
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


class _AuthPhoneState implements AuthPhoneState {
  const _AuthPhoneState({this.status = const StateStatus.initial(), this.phone, this.request});
  

@override@JsonKey() final  StateStatus status;
/// The number of the last sent code.
@override final  PhoneNumber? phone;
/// The last sent code; a new value opens the code step.
@override final  SmsCodeRequest? request;

/// Create a copy of AuthPhoneState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthPhoneStateCopyWith<_AuthPhoneState> get copyWith => __$AuthPhoneStateCopyWithImpl<_AuthPhoneState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthPhoneState&&(identical(other.status, status) || other.status == status)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.request, request) || other.request == request));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,phone,request);
}

@override
String toString() {
    return 'AuthPhoneState(status: $status, phone: $phone, request: $request)';
}


}

/// @nodoc
abstract mixin class _$AuthPhoneStateCopyWith<$Res> implements $AuthPhoneStateCopyWith<$Res> {
  factory _$AuthPhoneStateCopyWith(_AuthPhoneState value, $Res Function(_AuthPhoneState) _then) = __$AuthPhoneStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, PhoneNumber? phone, SmsCodeRequest? request
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$AuthPhoneStateCopyWithImpl<$Res>
    implements _$AuthPhoneStateCopyWith<$Res> {
  __$AuthPhoneStateCopyWithImpl(this._self, this._then);

  final _AuthPhoneState _self;
  final $Res Function(_AuthPhoneState) _then;

/// Create a copy of AuthPhoneState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? phone = freezed,Object? request = freezed,}) {
  return _then(_AuthPhoneState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber?,request: freezed == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as SmsCodeRequest?,
  ));
}

/// Create a copy of AuthPhoneState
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
