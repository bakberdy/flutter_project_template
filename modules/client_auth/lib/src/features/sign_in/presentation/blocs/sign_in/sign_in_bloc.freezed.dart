// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sign_in_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SignInEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignInEvent()';
}


}

/// @nodoc
class $SignInEventCopyWith<$Res>  {
$SignInEventCopyWith(SignInEvent _, $Res Function(SignInEvent) __);
}



/// @nodoc


class _Started implements SignInEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignInEvent.started()';
}


}




/// @nodoc


class _CodeRequested implements SignInEvent {
  const _CodeRequested(this.phone);
  

 final  PhoneNumber phone;

/// Create a copy of SignInEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodeRequestedCopyWith<_CodeRequested> get copyWith => __$CodeRequestedCopyWithImpl<_CodeRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeRequested&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phone);
}

@override
String toString() {
    return 'SignInEvent.codeRequested(phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$CodeRequestedCopyWith<$Res> implements $SignInEventCopyWith<$Res> {
  factory _$CodeRequestedCopyWith(_CodeRequested value, $Res Function(_CodeRequested) _then) = __$CodeRequestedCopyWithImpl;
@useResult
$Res call({
 PhoneNumber phone
});




}
/// @nodoc
class __$CodeRequestedCopyWithImpl<$Res>
    implements _$CodeRequestedCopyWith<$Res> {
  __$CodeRequestedCopyWithImpl(this._self, this._then);

  final _CodeRequested _self;
  final $Res Function(_CodeRequested) _then;

/// Create a copy of SignInEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? phone = null,}) {
  return _then(_CodeRequested(
null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber,
  ));
}


}

/// @nodoc


class _PhoneEdited implements SignInEvent {
  const _PhoneEdited();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhoneEdited);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignInEvent.phoneEdited()';
}


}




/// @nodoc


class _CodeStepClosed implements SignInEvent {
  const _CodeStepClosed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeStepClosed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignInEvent.codeStepClosed()';
}


}




/// @nodoc


class _ProviderRequested implements SignInEvent {
  const _ProviderRequested(this.provider);
  

 final  IdentityProvider provider;

/// Create a copy of SignInEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderRequestedCopyWith<_ProviderRequested> get copyWith => __$ProviderRequestedCopyWithImpl<_ProviderRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderRequested&&(identical(other.provider, provider) || other.provider == provider));
}


@override
int get hashCode {
    return Object.hash(runtimeType,provider);
}

@override
String toString() {
    return 'SignInEvent.providerRequested(provider: $provider)';
}


}

/// @nodoc
abstract mixin class _$ProviderRequestedCopyWith<$Res> implements $SignInEventCopyWith<$Res> {
  factory _$ProviderRequestedCopyWith(_ProviderRequested value, $Res Function(_ProviderRequested) _then) = __$ProviderRequestedCopyWithImpl;
@useResult
$Res call({
 IdentityProvider provider
});




}
/// @nodoc
class __$ProviderRequestedCopyWithImpl<$Res>
    implements _$ProviderRequestedCopyWith<$Res> {
  __$ProviderRequestedCopyWithImpl(this._self, this._then);

  final _ProviderRequested _self;
  final $Res Function(_ProviderRequested) _then;

/// Create a copy of SignInEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? provider = null,}) {
  return _then(_ProviderRequested(
null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as IdentityProvider,
  ));
}


}

/// @nodoc


class _FollowUpClosed implements SignInEvent {
  const _FollowUpClosed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FollowUpClosed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignInEvent.followUpClosed()';
}


}




/// @nodoc
mixin _$SignInState {

/// The SMS code request.
 StateStatus get codeStatus;/// The number of the last sent code.
 PhoneNumber? get phone;/// The last sent code; a new value opens the code step.
 SmsCodeRequest? get request;/// The provider sign-in.
 StateStatus get providerStatus;/// Set once a provider sign-in succeeded.
 SignInOutcome? get outcome;/// "Get code".
 ButtonStatus get getCodeButton;/// The "Continue with" button of each provider this platform offers.
 Map<IdentityProvider, ButtonStatus> get providerButtons;
/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInStateCopyWith<SignInState> get copyWith => _$SignInStateCopyWithImpl<SignInState>(this as SignInState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SignInState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInState&&(identical(other.codeStatus, _this.codeStatus) || other.codeStatus == _this.codeStatus)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.providerStatus, _this.providerStatus) || other.providerStatus == _this.providerStatus)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.getCodeButton, _this.getCodeButton) || other.getCodeButton == _this.getCodeButton)&&const DeepCollectionEquality().equals(other.providerButtons, _this.providerButtons));
}


@override
int get hashCode {
  final _this = this as SignInState;
  return Object.hash(runtimeType,_this.codeStatus,_this.phone,_this.request,_this.providerStatus,_this.outcome,_this.getCodeButton,const DeepCollectionEquality().hash(_this.providerButtons));
}

@override
String toString() {
  final _this = this as SignInState;
  return 'SignInState(codeStatus: ${_this.codeStatus}, phone: ${_this.phone}, request: ${_this.request}, providerStatus: ${_this.providerStatus}, outcome: ${_this.outcome}, getCodeButton: ${_this.getCodeButton}, providerButtons: ${_this.providerButtons})';
}


}

/// @nodoc
abstract mixin class $SignInStateCopyWith<$Res>  {
  factory $SignInStateCopyWith(SignInState value, $Res Function(SignInState) _then) = _$SignInStateCopyWithImpl;
@useResult
$Res call({
 StateStatus codeStatus, PhoneNumber? phone, SmsCodeRequest? request, StateStatus providerStatus, SignInOutcome? outcome, ButtonStatus getCodeButton, Map<IdentityProvider, ButtonStatus> providerButtons
});


$StateStatusCopyWith<$Res> get codeStatus;$StateStatusCopyWith<$Res> get providerStatus;

}
/// @nodoc
class _$SignInStateCopyWithImpl<$Res>
    implements $SignInStateCopyWith<$Res> {
  _$SignInStateCopyWithImpl(this._self, this._then);

  final SignInState _self;
  final $Res Function(SignInState) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? codeStatus = null,Object? phone = freezed,Object? request = freezed,Object? providerStatus = null,Object? outcome = freezed,Object? getCodeButton = null,Object? providerButtons = null,}) {
  return _then(SignInState(
codeStatus: null == codeStatus ? _self.codeStatus : codeStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber?,request: freezed == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as SmsCodeRequest?,providerStatus: null == providerStatus ? _self.providerStatus : providerStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SignInOutcome?,getCodeButton: null == getCodeButton ? _self.getCodeButton : getCodeButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,providerButtons: null == providerButtons ? _self.providerButtons : providerButtons // ignore: cast_nullable_to_non_nullable
as Map<IdentityProvider, ButtonStatus>,
  ));
}
/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get codeStatus {
  
  return $StateStatusCopyWith<$Res>(_self.codeStatus, (value) {
    return _then(_self.copyWith(codeStatus: value));
  });
}/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get providerStatus {
  
  return $StateStatusCopyWith<$Res>(_self.providerStatus, (value) {
    return _then(_self.copyWith(providerStatus: value));
  });
}
}



/// @nodoc


class _SignInState implements SignInState {
  const _SignInState({this.codeStatus = const StateStatus.initial(), this.phone, this.request, this.providerStatus = const StateStatus.initial(), this.outcome, this.getCodeButton = ButtonStatus.enabled,  Map<IdentityProvider, ButtonStatus> providerButtons = const <IdentityProvider, ButtonStatus>{}}): _providerButtons = providerButtons;
  

/// The SMS code request.
@override@JsonKey() final  StateStatus codeStatus;
/// The number of the last sent code.
@override final  PhoneNumber? phone;
/// The last sent code; a new value opens the code step.
@override final  SmsCodeRequest? request;
/// The provider sign-in.
@override@JsonKey() final  StateStatus providerStatus;
/// Set once a provider sign-in succeeded.
@override final  SignInOutcome? outcome;
/// "Get code".
@override@JsonKey() final  ButtonStatus getCodeButton;
/// The "Continue with" button of each provider this platform offers.
 final  Map<IdentityProvider, ButtonStatus> _providerButtons;
/// The "Continue with" button of each provider this platform offers.
@override@JsonKey() Map<IdentityProvider, ButtonStatus> get providerButtons {
  if (_providerButtons is EqualUnmodifiableMapView) return _providerButtons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_providerButtons);
}


/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignInStateCopyWith<_SignInState> get copyWith => __$SignInStateCopyWithImpl<_SignInState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignInState&&(identical(other.codeStatus, codeStatus) || other.codeStatus == codeStatus)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.request, request) || other.request == request)&&(identical(other.providerStatus, providerStatus) || other.providerStatus == providerStatus)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.getCodeButton, getCodeButton) || other.getCodeButton == getCodeButton)&&const DeepCollectionEquality().equals(other.providerButtons, _providerButtons));
}


@override
int get hashCode {
    return Object.hash(runtimeType,codeStatus,phone,request,providerStatus,outcome,getCodeButton,const DeepCollectionEquality().hash(_providerButtons));
}

@override
String toString() {
    return 'SignInState(codeStatus: $codeStatus, phone: $phone, request: $request, providerStatus: $providerStatus, outcome: $outcome, getCodeButton: $getCodeButton, providerButtons: $providerButtons)';
}


}

/// @nodoc
abstract mixin class _$SignInStateCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory _$SignInStateCopyWith(_SignInState value, $Res Function(_SignInState) _then) = __$SignInStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus codeStatus, PhoneNumber? phone, SmsCodeRequest? request, StateStatus providerStatus, SignInOutcome? outcome, ButtonStatus getCodeButton, Map<IdentityProvider, ButtonStatus> providerButtons
});


@override $StateStatusCopyWith<$Res> get codeStatus;@override $StateStatusCopyWith<$Res> get providerStatus;

}
/// @nodoc
class __$SignInStateCopyWithImpl<$Res>
    implements _$SignInStateCopyWith<$Res> {
  __$SignInStateCopyWithImpl(this._self, this._then);

  final _SignInState _self;
  final $Res Function(_SignInState) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? codeStatus = null,Object? phone = freezed,Object? request = freezed,Object? providerStatus = null,Object? outcome = freezed,Object? getCodeButton = null,Object? providerButtons = null,}) {
  return _then(_SignInState(
codeStatus: null == codeStatus ? _self.codeStatus : codeStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber?,request: freezed == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as SmsCodeRequest?,providerStatus: null == providerStatus ? _self.providerStatus : providerStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SignInOutcome?,getCodeButton: null == getCodeButton ? _self.getCodeButton : getCodeButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,providerButtons: null == providerButtons ? _self._providerButtons : providerButtons // ignore: cast_nullable_to_non_nullable
as Map<IdentityProvider, ButtonStatus>,
  ));
}

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get codeStatus {
  
  return $StateStatusCopyWith<$Res>(_self.codeStatus, (value) {
    return _then(_self.copyWith(codeStatus: value));
  });
}/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get providerStatus {
  
  return $StateStatusCopyWith<$Res>(_self.providerStatus, (value) {
    return _then(_self.copyWith(providerStatus: value));
  });
}
}

// dart format on
