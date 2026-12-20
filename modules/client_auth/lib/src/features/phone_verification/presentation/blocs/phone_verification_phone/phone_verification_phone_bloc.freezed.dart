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


class _Started implements PhoneVerificationPhoneEvent {
  const _Started({this.region});
  

 final  String? region;

/// Create a copy of PhoneVerificationPhoneEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.region, region) || other.region == region));
}


@override
int get hashCode {
    return Object.hash(runtimeType,region);
}

@override
String toString() {
    return 'PhoneVerificationPhoneEvent.started(region: $region)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $PhoneVerificationPhoneEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@useResult
$Res call({
 String? region
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of PhoneVerificationPhoneEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? region = freezed,}) {
  return _then(_Started(
region: freezed == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _Submitted implements PhoneVerificationPhoneEvent {
  const _Submitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Submitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationPhoneEvent.submitted()';
}


}




/// @nodoc


class _CountryChanged implements PhoneVerificationPhoneEvent {
  const _CountryChanged(this.country);
  

 final  DsCountry country;

/// Create a copy of PhoneVerificationPhoneEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CountryChangedCopyWith<_CountryChanged> get copyWith => __$CountryChangedCopyWithImpl<_CountryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CountryChanged&&(identical(other.country, country) || other.country == country));
}


@override
int get hashCode {
    return Object.hash(runtimeType,country);
}

@override
String toString() {
    return 'PhoneVerificationPhoneEvent.countryChanged(country: $country)';
}


}

/// @nodoc
abstract mixin class _$CountryChangedCopyWith<$Res> implements $PhoneVerificationPhoneEventCopyWith<$Res> {
  factory _$CountryChangedCopyWith(_CountryChanged value, $Res Function(_CountryChanged) _then) = __$CountryChangedCopyWithImpl;
@useResult
$Res call({
 DsCountry country
});




}
/// @nodoc
class __$CountryChangedCopyWithImpl<$Res>
    implements _$CountryChangedCopyWith<$Res> {
  __$CountryChangedCopyWithImpl(this._self, this._then);

  final _CountryChanged _self;
  final $Res Function(_CountryChanged) _then;

/// Create a copy of PhoneVerificationPhoneEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? country = null,}) {
  return _then(_CountryChanged(
null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as DsCountry,
  ));
}


}

/// @nodoc


class _NumberChanged implements PhoneVerificationPhoneEvent {
  const _NumberChanged(this.text);
  

 final  String text;

/// Create a copy of PhoneVerificationPhoneEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NumberChangedCopyWith<_NumberChanged> get copyWith => __$NumberChangedCopyWithImpl<_NumberChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NumberChanged&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'PhoneVerificationPhoneEvent.numberChanged(text: $text)';
}


}

/// @nodoc
abstract mixin class _$NumberChangedCopyWith<$Res> implements $PhoneVerificationPhoneEventCopyWith<$Res> {
  factory _$NumberChangedCopyWith(_NumberChanged value, $Res Function(_NumberChanged) _then) = __$NumberChangedCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class __$NumberChangedCopyWithImpl<$Res>
    implements _$NumberChangedCopyWith<$Res> {
  __$NumberChangedCopyWithImpl(this._self, this._then);

  final _NumberChanged _self;
  final $Res Function(_NumberChanged) _then;

/// Create a copy of PhoneVerificationPhoneEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(_NumberChanged(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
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

 StateStatus get status;/// The country of the number field.
 DsCountry get country;/// The number as typed; invalid with the failure of a refused number.
 FieldState<String> get number;/// The number of the last request.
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationPhoneState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.getCodeButton, _this.getCodeButton) || other.getCodeButton == _this.getCodeButton));
}


@override
int get hashCode {
  final _this = this as PhoneVerificationPhoneState;
  return Object.hash(runtimeType,_this.status,_this.country,_this.number,_this.phone,_this.outcome,_this.getCodeButton);
}

@override
String toString() {
  final _this = this as PhoneVerificationPhoneState;
  return 'PhoneVerificationPhoneState(status: ${_this.status}, country: ${_this.country}, number: ${_this.number}, phone: ${_this.phone}, outcome: ${_this.outcome}, getCodeButton: ${_this.getCodeButton})';
}


}

/// @nodoc
abstract mixin class $PhoneVerificationPhoneStateCopyWith<$Res>  {
  factory $PhoneVerificationPhoneStateCopyWith(PhoneVerificationPhoneState value, $Res Function(PhoneVerificationPhoneState) _then) = _$PhoneVerificationPhoneStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, DsCountry country, FieldState<String> number, PhoneNumber? phone, PhoneCodeRequestOutcome? outcome, ButtonStatus getCodeButton
});


$StateStatusCopyWith<$Res> get status;$FieldStateCopyWith<String, $Res> get number;

}
/// @nodoc
class _$PhoneVerificationPhoneStateCopyWithImpl<$Res>
    implements $PhoneVerificationPhoneStateCopyWith<$Res> {
  _$PhoneVerificationPhoneStateCopyWithImpl(this._self, this._then);

  final PhoneVerificationPhoneState _self;
  final $Res Function(PhoneVerificationPhoneState) _then;

/// Create a copy of PhoneVerificationPhoneState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? country = null,Object? number = null,Object? phone = freezed,Object? outcome = freezed,Object? getCodeButton = null,}) {
  return _then(PhoneVerificationPhoneState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as DsCountry,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as FieldState<String>,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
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
}/// Create a copy of PhoneVerificationPhoneState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldStateCopyWith<String, $Res> get number {
  
  return $FieldStateCopyWith<String, $Res>(_self.number, (value) {
    return _then(_self.copyWith(number: value));
  });
}
}



/// @nodoc


class _PhoneVerificationPhoneState implements PhoneVerificationPhoneState {
  const _PhoneVerificationPhoneState({this.status = const StateStatus.initial(), this.country = DsCountry.fallback, this.number = const FieldState<String>(value: ''), this.phone, this.outcome, this.getCodeButton = ButtonStatus.enabled});
  

@override@JsonKey() final  StateStatus status;
/// The country of the number field.
@override@JsonKey() final  DsCountry country;
/// The number as typed; invalid with the failure of a refused number.
@override@JsonKey() final  FieldState<String> number;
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhoneVerificationPhoneState&&(identical(other.status, status) || other.status == status)&&(identical(other.country, country) || other.country == country)&&(identical(other.number, number) || other.number == number)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.getCodeButton, getCodeButton) || other.getCodeButton == getCodeButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,country,number,phone,outcome,getCodeButton);
}

@override
String toString() {
    return 'PhoneVerificationPhoneState(status: $status, country: $country, number: $number, phone: $phone, outcome: $outcome, getCodeButton: $getCodeButton)';
}


}

/// @nodoc
abstract mixin class _$PhoneVerificationPhoneStateCopyWith<$Res> implements $PhoneVerificationPhoneStateCopyWith<$Res> {
  factory _$PhoneVerificationPhoneStateCopyWith(_PhoneVerificationPhoneState value, $Res Function(_PhoneVerificationPhoneState) _then) = __$PhoneVerificationPhoneStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, DsCountry country, FieldState<String> number, PhoneNumber? phone, PhoneCodeRequestOutcome? outcome, ButtonStatus getCodeButton
});


@override $StateStatusCopyWith<$Res> get status;@override $FieldStateCopyWith<String, $Res> get number;

}
/// @nodoc
class __$PhoneVerificationPhoneStateCopyWithImpl<$Res>
    implements _$PhoneVerificationPhoneStateCopyWith<$Res> {
  __$PhoneVerificationPhoneStateCopyWithImpl(this._self, this._then);

  final _PhoneVerificationPhoneState _self;
  final $Res Function(_PhoneVerificationPhoneState) _then;

/// Create a copy of PhoneVerificationPhoneState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? country = null,Object? number = null,Object? phone = freezed,Object? outcome = freezed,Object? getCodeButton = null,}) {
  return _then(_PhoneVerificationPhoneState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as DsCountry,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as FieldState<String>,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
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
}/// Create a copy of PhoneVerificationPhoneState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldStateCopyWith<String, $Res> get number {
  
  return $FieldStateCopyWith<String, $Res>(_self.number, (value) {
    return _then(_self.copyWith(number: value));
  });
}
}

// dart format on
