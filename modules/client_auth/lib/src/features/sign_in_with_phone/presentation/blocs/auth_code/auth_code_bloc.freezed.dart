// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_code_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthCodeEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthCodeEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthCodeEvent()';
}


}

/// @nodoc
class $AuthCodeEventCopyWith<$Res>  {
$AuthCodeEventCopyWith(AuthCodeEvent _, $Res Function(AuthCodeEvent) __);
}



/// @nodoc


class _Submitted implements AuthCodeEvent {
  const _Submitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Submitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthCodeEvent.submitted()';
}


}




/// @nodoc


class _CodeChanged implements AuthCodeEvent {
  const _CodeChanged(this.text);
  

 final  String text;

/// Create a copy of AuthCodeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodeChangedCopyWith<_CodeChanged> get copyWith => __$CodeChangedCopyWithImpl<_CodeChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeChanged&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'AuthCodeEvent.codeChanged(text: $text)';
}


}

/// @nodoc
abstract mixin class _$CodeChangedCopyWith<$Res> implements $AuthCodeEventCopyWith<$Res> {
  factory _$CodeChangedCopyWith(_CodeChanged value, $Res Function(_CodeChanged) _then) = __$CodeChangedCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class __$CodeChangedCopyWithImpl<$Res>
    implements _$CodeChangedCopyWith<$Res> {
  __$CodeChangedCopyWithImpl(this._self, this._then);

  final _CodeChanged _self;
  final $Res Function(_CodeChanged) _then;

/// Create a copy of AuthCodeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(_CodeChanged(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ResendRequested implements AuthCodeEvent {
  const _ResendRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResendRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthCodeEvent.resendRequested()';
}


}




/// @nodoc
mixin _$AuthCodeState {

 PhoneNumber get phone;/// The code being entered; a resend replaces it.
 SmsCodeRequest get request;/// The code as typed: invalid with a refused code, and no longer
/// enabled once the code cannot be used (a new one is needed).
 FieldState<String> get code;/// Verification of the entered code.
 StateStatus get status;/// Sending a new code.
 StateStatus get resendStatus;/// Continue: loads while the code is checked, disabled while a new code
/// is sent, until the code is complete, and once the code is verified.
 ButtonStatus get submitButton;/// "Send a new code": loads while it is sent, disabled while the code is
/// checked and once it is verified.
 ButtonStatus get resendButton;/// Set once the code is verified.
 SignInOutcome? get outcome;
/// Create a copy of AuthCodeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthCodeStateCopyWith<AuthCodeState> get copyWith => _$AuthCodeStateCopyWithImpl<AuthCodeState>(this as AuthCodeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthCodeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthCodeState&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.resendStatus, _this.resendStatus) || other.resendStatus == _this.resendStatus)&&(identical(other.submitButton, _this.submitButton) || other.submitButton == _this.submitButton)&&(identical(other.resendButton, _this.resendButton) || other.resendButton == _this.resendButton)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome));
}


@override
int get hashCode {
  final _this = this as AuthCodeState;
  return Object.hash(runtimeType,_this.phone,_this.request,_this.code,_this.status,_this.resendStatus,_this.submitButton,_this.resendButton,_this.outcome);
}

@override
String toString() {
  final _this = this as AuthCodeState;
  return 'AuthCodeState(phone: ${_this.phone}, request: ${_this.request}, code: ${_this.code}, status: ${_this.status}, resendStatus: ${_this.resendStatus}, submitButton: ${_this.submitButton}, resendButton: ${_this.resendButton}, outcome: ${_this.outcome})';
}


}

/// @nodoc
abstract mixin class $AuthCodeStateCopyWith<$Res>  {
  factory $AuthCodeStateCopyWith(AuthCodeState value, $Res Function(AuthCodeState) _then) = _$AuthCodeStateCopyWithImpl;
@useResult
$Res call({
 PhoneNumber phone, SmsCodeRequest request, FieldState<String> code, StateStatus status, StateStatus resendStatus, ButtonStatus submitButton, ButtonStatus resendButton, SignInOutcome? outcome
});


$FieldStateCopyWith<String, $Res> get code;$StateStatusCopyWith<$Res> get status;$StateStatusCopyWith<$Res> get resendStatus;

}
/// @nodoc
class _$AuthCodeStateCopyWithImpl<$Res>
    implements $AuthCodeStateCopyWith<$Res> {
  _$AuthCodeStateCopyWithImpl(this._self, this._then);

  final AuthCodeState _self;
  final $Res Function(AuthCodeState) _then;

/// Create a copy of AuthCodeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = null,Object? request = null,Object? code = null,Object? status = null,Object? resendStatus = null,Object? submitButton = null,Object? resendButton = null,Object? outcome = freezed,}) {
  return _then(AuthCodeState(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber,request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as SmsCodeRequest,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as FieldState<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,resendStatus: null == resendStatus ? _self.resendStatus : resendStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,submitButton: null == submitButton ? _self.submitButton : submitButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,resendButton: null == resendButton ? _self.resendButton : resendButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SignInOutcome?,
  ));
}
/// Create a copy of AuthCodeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldStateCopyWith<String, $Res> get code {
  
  return $FieldStateCopyWith<String, $Res>(_self.code, (value) {
    return _then(_self.copyWith(code: value));
  });
}/// Create a copy of AuthCodeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of AuthCodeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get resendStatus {
  
  return $StateStatusCopyWith<$Res>(_self.resendStatus, (value) {
    return _then(_self.copyWith(resendStatus: value));
  });
}
}



/// @nodoc


class _AuthCodeState implements AuthCodeState {
  const _AuthCodeState({required this.phone, required this.request, this.code = const FieldState<String>(value: ''), this.status = const StateStatus.initial(), this.resendStatus = const StateStatus.initial(), this.submitButton = ButtonStatus.disabled, this.resendButton = ButtonStatus.enabled, this.outcome});
  

@override final  PhoneNumber phone;
/// The code being entered; a resend replaces it.
@override final  SmsCodeRequest request;
/// The code as typed: invalid with a refused code, and no longer
/// enabled once the code cannot be used (a new one is needed).
@override@JsonKey() final  FieldState<String> code;
/// Verification of the entered code.
@override@JsonKey() final  StateStatus status;
/// Sending a new code.
@override@JsonKey() final  StateStatus resendStatus;
/// Continue: loads while the code is checked, disabled while a new code
/// is sent, until the code is complete, and once the code is verified.
@override@JsonKey() final  ButtonStatus submitButton;
/// "Send a new code": loads while it is sent, disabled while the code is
/// checked and once it is verified.
@override@JsonKey() final  ButtonStatus resendButton;
/// Set once the code is verified.
@override final  SignInOutcome? outcome;

/// Create a copy of AuthCodeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthCodeStateCopyWith<_AuthCodeState> get copyWith => __$AuthCodeStateCopyWithImpl<_AuthCodeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthCodeState&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.request, request) || other.request == request)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.resendStatus, resendStatus) || other.resendStatus == resendStatus)&&(identical(other.submitButton, submitButton) || other.submitButton == submitButton)&&(identical(other.resendButton, resendButton) || other.resendButton == resendButton)&&(identical(other.outcome, outcome) || other.outcome == outcome));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phone,request,code,status,resendStatus,submitButton,resendButton,outcome);
}

@override
String toString() {
    return 'AuthCodeState(phone: $phone, request: $request, code: $code, status: $status, resendStatus: $resendStatus, submitButton: $submitButton, resendButton: $resendButton, outcome: $outcome)';
}


}

/// @nodoc
abstract mixin class _$AuthCodeStateCopyWith<$Res> implements $AuthCodeStateCopyWith<$Res> {
  factory _$AuthCodeStateCopyWith(_AuthCodeState value, $Res Function(_AuthCodeState) _then) = __$AuthCodeStateCopyWithImpl;
@override @useResult
$Res call({
 PhoneNumber phone, SmsCodeRequest request, FieldState<String> code, StateStatus status, StateStatus resendStatus, ButtonStatus submitButton, ButtonStatus resendButton, SignInOutcome? outcome
});


@override $FieldStateCopyWith<String, $Res> get code;@override $StateStatusCopyWith<$Res> get status;@override $StateStatusCopyWith<$Res> get resendStatus;

}
/// @nodoc
class __$AuthCodeStateCopyWithImpl<$Res>
    implements _$AuthCodeStateCopyWith<$Res> {
  __$AuthCodeStateCopyWithImpl(this._self, this._then);

  final _AuthCodeState _self;
  final $Res Function(_AuthCodeState) _then;

/// Create a copy of AuthCodeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = null,Object? request = null,Object? code = null,Object? status = null,Object? resendStatus = null,Object? submitButton = null,Object? resendButton = null,Object? outcome = freezed,}) {
  return _then(_AuthCodeState(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber,request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as SmsCodeRequest,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as FieldState<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,resendStatus: null == resendStatus ? _self.resendStatus : resendStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,submitButton: null == submitButton ? _self.submitButton : submitButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,resendButton: null == resendButton ? _self.resendButton : resendButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SignInOutcome?,
  ));
}

/// Create a copy of AuthCodeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldStateCopyWith<String, $Res> get code {
  
  return $FieldStateCopyWith<String, $Res>(_self.code, (value) {
    return _then(_self.copyWith(code: value));
  });
}/// Create a copy of AuthCodeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of AuthCodeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get resendStatus {
  
  return $StateStatusCopyWith<$Res>(_self.resendStatus, (value) {
    return _then(_self.copyWith(resendStatus: value));
  });
}
}

// dart format on
