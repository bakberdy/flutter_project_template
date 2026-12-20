// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'phone_verification_code_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhoneVerificationCodeEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationCodeEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationCodeEvent()';
}


}

/// @nodoc
class $PhoneVerificationCodeEventCopyWith<$Res>  {
$PhoneVerificationCodeEventCopyWith(PhoneVerificationCodeEvent _, $Res Function(PhoneVerificationCodeEvent) __);
}



/// @nodoc


class _Submitted implements PhoneVerificationCodeEvent {
  const _Submitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Submitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationCodeEvent.submitted()';
}


}




/// @nodoc


class _CodeChanged implements PhoneVerificationCodeEvent {
  const _CodeChanged(this.text);
  

 final  String text;

/// Create a copy of PhoneVerificationCodeEvent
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
    return 'PhoneVerificationCodeEvent.codeChanged(text: $text)';
}


}

/// @nodoc
abstract mixin class _$CodeChangedCopyWith<$Res> implements $PhoneVerificationCodeEventCopyWith<$Res> {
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

/// Create a copy of PhoneVerificationCodeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(_CodeChanged(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ResendRequested implements PhoneVerificationCodeEvent {
  const _ResendRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResendRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationCodeEvent.resendRequested()';
}


}




/// @nodoc


class _LinkStepClosed implements PhoneVerificationCodeEvent {
  const _LinkStepClosed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkStepClosed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationCodeEvent.linkStepClosed()';
}


}




/// @nodoc
mixin _$PhoneVerificationCodeState {

 PhoneNumber get phone;/// The code being entered; a resend replaces it.
 SmsCodeRequest get request;/// The code as typed: invalid with a refused code, and no longer
/// enabled once the code cannot be used (a new one is needed).
 FieldState<String> get code;/// Verification of the entered code.
 StateStatus get status;/// Sending a new code.
 StateStatus get resendStatus;/// How the flow goes on: set once the code is verified, or when a new
/// code finds the phone verified already.
 PhoneVerificationOutcome? get outcome;/// Continue: loads while the code is checked, disabled while a new code
/// is sent, until the code is complete, and while the flow goes on.
 ButtonStatus get submitButton;/// "Send a new code": loads while it is sent, disabled while the code is
/// checked and while the flow goes on.
 ButtonStatus get resendButton;
/// Create a copy of PhoneVerificationCodeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhoneVerificationCodeStateCopyWith<PhoneVerificationCodeState> get copyWith => _$PhoneVerificationCodeStateCopyWithImpl<PhoneVerificationCodeState>(this as PhoneVerificationCodeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhoneVerificationCodeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationCodeState&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.resendStatus, _this.resendStatus) || other.resendStatus == _this.resendStatus)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.submitButton, _this.submitButton) || other.submitButton == _this.submitButton)&&(identical(other.resendButton, _this.resendButton) || other.resendButton == _this.resendButton));
}


@override
int get hashCode {
  final _this = this as PhoneVerificationCodeState;
  return Object.hash(runtimeType,_this.phone,_this.request,_this.code,_this.status,_this.resendStatus,_this.outcome,_this.submitButton,_this.resendButton);
}

@override
String toString() {
  final _this = this as PhoneVerificationCodeState;
  return 'PhoneVerificationCodeState(phone: ${_this.phone}, request: ${_this.request}, code: ${_this.code}, status: ${_this.status}, resendStatus: ${_this.resendStatus}, outcome: ${_this.outcome}, submitButton: ${_this.submitButton}, resendButton: ${_this.resendButton})';
}


}

/// @nodoc
abstract mixin class $PhoneVerificationCodeStateCopyWith<$Res>  {
  factory $PhoneVerificationCodeStateCopyWith(PhoneVerificationCodeState value, $Res Function(PhoneVerificationCodeState) _then) = _$PhoneVerificationCodeStateCopyWithImpl;
@useResult
$Res call({
 PhoneNumber phone, SmsCodeRequest request, FieldState<String> code, StateStatus status, StateStatus resendStatus, PhoneVerificationOutcome? outcome, ButtonStatus submitButton, ButtonStatus resendButton
});


$FieldStateCopyWith<String, $Res> get code;$StateStatusCopyWith<$Res> get status;$StateStatusCopyWith<$Res> get resendStatus;

}
/// @nodoc
class _$PhoneVerificationCodeStateCopyWithImpl<$Res>
    implements $PhoneVerificationCodeStateCopyWith<$Res> {
  _$PhoneVerificationCodeStateCopyWithImpl(this._self, this._then);

  final PhoneVerificationCodeState _self;
  final $Res Function(PhoneVerificationCodeState) _then;

/// Create a copy of PhoneVerificationCodeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = null,Object? request = null,Object? code = null,Object? status = null,Object? resendStatus = null,Object? outcome = freezed,Object? submitButton = null,Object? resendButton = null,}) {
  return _then(PhoneVerificationCodeState(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber,request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as SmsCodeRequest,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as FieldState<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,resendStatus: null == resendStatus ? _self.resendStatus : resendStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as PhoneVerificationOutcome?,submitButton: null == submitButton ? _self.submitButton : submitButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,resendButton: null == resendButton ? _self.resendButton : resendButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}
/// Create a copy of PhoneVerificationCodeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldStateCopyWith<String, $Res> get code {
  
  return $FieldStateCopyWith<String, $Res>(_self.code, (value) {
    return _then(_self.copyWith(code: value));
  });
}/// Create a copy of PhoneVerificationCodeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of PhoneVerificationCodeState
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


class _PhoneVerificationCodeState implements PhoneVerificationCodeState {
  const _PhoneVerificationCodeState({required this.phone, required this.request, this.code = const FieldState<String>(value: ''), this.status = const StateStatus.initial(), this.resendStatus = const StateStatus.initial(), this.outcome, this.submitButton = ButtonStatus.disabled, this.resendButton = ButtonStatus.enabled});
  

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
/// How the flow goes on: set once the code is verified, or when a new
/// code finds the phone verified already.
@override final  PhoneVerificationOutcome? outcome;
/// Continue: loads while the code is checked, disabled while a new code
/// is sent, until the code is complete, and while the flow goes on.
@override@JsonKey() final  ButtonStatus submitButton;
/// "Send a new code": loads while it is sent, disabled while the code is
/// checked and while the flow goes on.
@override@JsonKey() final  ButtonStatus resendButton;

/// Create a copy of PhoneVerificationCodeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhoneVerificationCodeStateCopyWith<_PhoneVerificationCodeState> get copyWith => __$PhoneVerificationCodeStateCopyWithImpl<_PhoneVerificationCodeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhoneVerificationCodeState&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.request, request) || other.request == request)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.resendStatus, resendStatus) || other.resendStatus == resendStatus)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.submitButton, submitButton) || other.submitButton == submitButton)&&(identical(other.resendButton, resendButton) || other.resendButton == resendButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phone,request,code,status,resendStatus,outcome,submitButton,resendButton);
}

@override
String toString() {
    return 'PhoneVerificationCodeState(phone: $phone, request: $request, code: $code, status: $status, resendStatus: $resendStatus, outcome: $outcome, submitButton: $submitButton, resendButton: $resendButton)';
}


}

/// @nodoc
abstract mixin class _$PhoneVerificationCodeStateCopyWith<$Res> implements $PhoneVerificationCodeStateCopyWith<$Res> {
  factory _$PhoneVerificationCodeStateCopyWith(_PhoneVerificationCodeState value, $Res Function(_PhoneVerificationCodeState) _then) = __$PhoneVerificationCodeStateCopyWithImpl;
@override @useResult
$Res call({
 PhoneNumber phone, SmsCodeRequest request, FieldState<String> code, StateStatus status, StateStatus resendStatus, PhoneVerificationOutcome? outcome, ButtonStatus submitButton, ButtonStatus resendButton
});


@override $FieldStateCopyWith<String, $Res> get code;@override $StateStatusCopyWith<$Res> get status;@override $StateStatusCopyWith<$Res> get resendStatus;

}
/// @nodoc
class __$PhoneVerificationCodeStateCopyWithImpl<$Res>
    implements _$PhoneVerificationCodeStateCopyWith<$Res> {
  __$PhoneVerificationCodeStateCopyWithImpl(this._self, this._then);

  final _PhoneVerificationCodeState _self;
  final $Res Function(_PhoneVerificationCodeState) _then;

/// Create a copy of PhoneVerificationCodeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = null,Object? request = null,Object? code = null,Object? status = null,Object? resendStatus = null,Object? outcome = freezed,Object? submitButton = null,Object? resendButton = null,}) {
  return _then(_PhoneVerificationCodeState(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber,request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as SmsCodeRequest,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as FieldState<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,resendStatus: null == resendStatus ? _self.resendStatus : resendStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as PhoneVerificationOutcome?,submitButton: null == submitButton ? _self.submitButton : submitButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,resendButton: null == resendButton ? _self.resendButton : resendButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}

/// Create a copy of PhoneVerificationCodeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldStateCopyWith<String, $Res> get code {
  
  return $FieldStateCopyWith<String, $Res>(_self.code, (value) {
    return _then(_self.copyWith(code: value));
  });
}/// Create a copy of PhoneVerificationCodeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of PhoneVerificationCodeState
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
