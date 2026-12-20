// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'phone_verification_phone_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhoneVerificationPhoneEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationPhoneEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationPhoneEvent()';
}


}

/// @nodoc
class $PhoneVerificationPhoneEventCopyWith<$Res>  {
$PhoneVerificationPhoneEventCopyWith(PhoneVerificationPhoneEvent _, $Res Function(PhoneVerificationPhoneEvent) __);
}



/// @nodoc


class _Submitted implements PhoneVerificationPhoneEvent {
  const _Submitted(this.phone);
  

 final  PhoneNumber phone;

/// Create a copy of PhoneVerificationPhoneEvent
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
    return 'PhoneVerificationPhoneEvent.submitted(phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$SubmittedCopyWith<$Res> implements $PhoneVerificationPhoneEventCopyWith<$Res> {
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

/// Create a copy of PhoneVerificationPhoneEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? phone = null,}) {
  return _then(_Submitted(
null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber,
  ));
}


}

/// @nodoc


class _Edited implements PhoneVerificationPhoneEvent {
  const _Edited();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Edited);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationPhoneEvent.edited()';
}


}




/// @nodoc


class _CodeStepClosed implements PhoneVerificationPhoneEvent {
  const _CodeStepClosed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeStepClosed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationPhoneEvent.codeStepClosed()';
}


}




/// @nodoc
mixin _$PhoneVerificationPhoneState {

 StateStatus get status;/// The number of the last request.
 PhoneNumber? get phone;/// What the last request did: a code was sent (the code step opens) or
/// the phone is verified already (the flow ends).
 PhoneCodeRequestOutcome? get outcome;/// "Get code": loads while it is sent, disabled while the code step is
/// open.
 ButtonStatus get getCodeButton;
/// Create a copy of PhoneVerificationPhoneState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhoneVerificationPhoneStateCopyWith<PhoneVerificationPhoneState> get copyWith => _$PhoneVerificationPhoneStateCopyWithImpl<PhoneVerificationPhoneState>(this as PhoneVerificationPhoneState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhoneVerificationPhoneState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationPhoneState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.getCodeButton, _this.getCodeButton) || other.getCodeButton == _this.getCodeButton));
}


@override
int get hashCode {
  final _this = this as PhoneVerificationPhoneState;
  return Object.hash(runtimeType,_this.status,_this.phone,_this.outcome,_this.getCodeButton);
}

@override
String toString() {
  final _this = this as PhoneVerificationPhoneState;
  return 'PhoneVerificationPhoneState(status: ${_this.status}, phone: ${_this.phone}, outcome: ${_this.outcome}, getCodeButton: ${_this.getCodeButton})';
}


}

/// @nodoc
abstract mixin class $PhoneVerificationPhoneStateCopyWith<$Res>  {
  factory $PhoneVerificationPhoneStateCopyWith(PhoneVerificationPhoneState value, $Res Function(PhoneVerificationPhoneState) _then) = _$PhoneVerificationPhoneStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, PhoneNumber? phone, PhoneCodeRequestOutcome? outcome, ButtonStatus getCodeButton
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$PhoneVerificationPhoneStateCopyWithImpl<$Res>
    implements $PhoneVerificationPhoneStateCopyWith<$Res> {
  _$PhoneVerificationPhoneStateCopyWithImpl(this._self, this._then);

  final PhoneVerificationPhoneState _self;
  final $Res Function(PhoneVerificationPhoneState) _then;

/// Create a copy of PhoneVerificationPhoneState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? phone = freezed,Object? outcome = freezed,Object? getCodeButton = null,}) {
  return _then(PhoneVerificationPhoneState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber?,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as PhoneCodeRequestOutcome?,getCodeButton: null == getCodeButton ? _self.getCodeButton : getCodeButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}
/// Create a copy of PhoneVerificationPhoneState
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


class _PhoneVerificationPhoneState implements PhoneVerificationPhoneState {
  const _PhoneVerificationPhoneState({this.status = const StateStatus.initial(), this.phone, this.outcome, this.getCodeButton = ButtonStatus.enabled});
  

@override@JsonKey() final  StateStatus status;
/// The number of the last request.
@override final  PhoneNumber? phone;
/// What the last request did: a code was sent (the code step opens) or
/// the phone is verified already (the flow ends).
@override final  PhoneCodeRequestOutcome? outcome;
/// "Get code": loads while it is sent, disabled while the code step is
/// open.
@override@JsonKey() final  ButtonStatus getCodeButton;

/// Create a copy of PhoneVerificationPhoneState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhoneVerificationPhoneStateCopyWith<_PhoneVerificationPhoneState> get copyWith => __$PhoneVerificationPhoneStateCopyWithImpl<_PhoneVerificationPhoneState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhoneVerificationPhoneState&&(identical(other.status, status) || other.status == status)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.getCodeButton, getCodeButton) || other.getCodeButton == getCodeButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,phone,outcome,getCodeButton);
}

@override
String toString() {
    return 'PhoneVerificationPhoneState(status: $status, phone: $phone, outcome: $outcome, getCodeButton: $getCodeButton)';
}


}

/// @nodoc
abstract mixin class _$PhoneVerificationPhoneStateCopyWith<$Res> implements $PhoneVerificationPhoneStateCopyWith<$Res> {
  factory _$PhoneVerificationPhoneStateCopyWith(_PhoneVerificationPhoneState value, $Res Function(_PhoneVerificationPhoneState) _then) = __$PhoneVerificationPhoneStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, PhoneNumber? phone, PhoneCodeRequestOutcome? outcome, ButtonStatus getCodeButton
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$PhoneVerificationPhoneStateCopyWithImpl<$Res>
    implements _$PhoneVerificationPhoneStateCopyWith<$Res> {
  __$PhoneVerificationPhoneStateCopyWithImpl(this._self, this._then);

  final _PhoneVerificationPhoneState _self;
  final $Res Function(_PhoneVerificationPhoneState) _then;

/// Create a copy of PhoneVerificationPhoneState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? phone = freezed,Object? outcome = freezed,Object? getCodeButton = null,}) {
  return _then(_PhoneVerificationPhoneState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber?,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as PhoneCodeRequestOutcome?,getCodeButton: null == getCodeButton ? _self.getCodeButton : getCodeButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}

/// Create a copy of PhoneVerificationPhoneState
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
