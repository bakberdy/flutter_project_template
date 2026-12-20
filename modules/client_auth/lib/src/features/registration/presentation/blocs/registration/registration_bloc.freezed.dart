// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'registration_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RegistrationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrationEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RegistrationEvent()';
}


}

/// @nodoc
class $RegistrationEventCopyWith<$Res>  {
$RegistrationEventCopyWith(RegistrationEvent _, $Res Function(RegistrationEvent) __);
}



/// @nodoc


class _Started implements RegistrationEvent {
  const _Started({required this.languageCode});
  

 final  String languageCode;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'RegistrationEvent.started(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_Started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _Retried implements RegistrationEvent {
  const _Retried({required this.languageCode});
  

 final  String languageCode;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RetriedCopyWith<_Retried> get copyWith => __$RetriedCopyWithImpl<_Retried>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Retried&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'RegistrationEvent.retried(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$RetriedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
  factory _$RetriedCopyWith(_Retried value, $Res Function(_Retried) _then) = __$RetriedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$RetriedCopyWithImpl<$Res>
    implements _$RetriedCopyWith<$Res> {
  __$RetriedCopyWithImpl(this._self, this._then);

  final _Retried _self;
  final $Res Function(_Retried) _then;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_Retried(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _DocumentsChanged implements RegistrationEvent {
  const _DocumentsChanged({required this.languageCode});
  

 final  String languageCode;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentsChangedCopyWith<_DocumentsChanged> get copyWith => __$DocumentsChangedCopyWithImpl<_DocumentsChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentsChanged&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'RegistrationEvent.documentsChanged(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$DocumentsChangedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
  factory _$DocumentsChangedCopyWith(_DocumentsChanged value, $Res Function(_DocumentsChanged) _then) = __$DocumentsChangedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$DocumentsChangedCopyWithImpl<$Res>
    implements _$DocumentsChangedCopyWith<$Res> {
  __$DocumentsChangedCopyWithImpl(this._self, this._then);

  final _DocumentsChanged _self;
  final $Res Function(_DocumentsChanged) _then;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_DocumentsChanged(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ConsentChanged implements RegistrationEvent {
  const _ConsentChanged({required this.id, required this.granted});
  

 final  String id;
 final  bool granted;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConsentChangedCopyWith<_ConsentChanged> get copyWith => __$ConsentChangedCopyWithImpl<_ConsentChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConsentChanged&&(identical(other.id, id) || other.id == id)&&(identical(other.granted, granted) || other.granted == granted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,granted);
}

@override
String toString() {
    return 'RegistrationEvent.consentChanged(id: $id, granted: $granted)';
}


}

/// @nodoc
abstract mixin class _$ConsentChangedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
  factory _$ConsentChangedCopyWith(_ConsentChanged value, $Res Function(_ConsentChanged) _then) = __$ConsentChangedCopyWithImpl;
@useResult
$Res call({
 String id, bool granted
});




}
/// @nodoc
class __$ConsentChangedCopyWithImpl<$Res>
    implements _$ConsentChangedCopyWith<$Res> {
  __$ConsentChangedCopyWithImpl(this._self, this._then);

  final _ConsentChanged _self;
  final $Res Function(_ConsentChanged) _then;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? granted = null,}) {
  return _then(_ConsentChanged(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _DisplayNameChanged implements RegistrationEvent {
  const _DisplayNameChanged(this.displayName);
  

 final  String displayName;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DisplayNameChangedCopyWith<_DisplayNameChanged> get copyWith => __$DisplayNameChangedCopyWithImpl<_DisplayNameChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DisplayNameChanged&&(identical(other.displayName, displayName) || other.displayName == displayName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,displayName);
}

@override
String toString() {
    return 'RegistrationEvent.displayNameChanged(displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class _$DisplayNameChangedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
  factory _$DisplayNameChangedCopyWith(_DisplayNameChanged value, $Res Function(_DisplayNameChanged) _then) = __$DisplayNameChangedCopyWithImpl;
@useResult
$Res call({
 String displayName
});




}
/// @nodoc
class __$DisplayNameChangedCopyWithImpl<$Res>
    implements _$DisplayNameChangedCopyWith<$Res> {
  __$DisplayNameChangedCopyWithImpl(this._self, this._then);

  final _DisplayNameChanged _self;
  final $Res Function(_DisplayNameChanged) _then;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? displayName = null,}) {
  return _then(_DisplayNameChanged(
null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _Submitted implements RegistrationEvent {
  const _Submitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Submitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RegistrationEvent.submitted()';
}


}




/// @nodoc
mixin _$RegistrationState {

/// Loading of the consents. An error keeps its failure while Retry runs.
 StateStatus get loadStatus;/// The consents and the ticked ones; set once loaded.
 RegistrationData? get data;/// As typed.
 String get displayName;/// Creation of the account: the status of the profile step.
 StateStatus get submitStatus;/// Retry on the load error.
 ButtonStatus get retryButton;/// Continue on the consents step: enabled once every required consent
/// is ticked.
 ButtonStatus get continueButton;/// Create the account: enabled once the consents are loaded, disabled
/// once the account is created.
 ButtonStatus get submitButton;
/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrationStateCopyWith<RegistrationState> get copyWith => _$RegistrationStateCopyWithImpl<RegistrationState>(this as RegistrationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RegistrationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrationState&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&(identical(other.data, _this.data) || other.data == _this.data)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.submitStatus, _this.submitStatus) || other.submitStatus == _this.submitStatus)&&(identical(other.retryButton, _this.retryButton) || other.retryButton == _this.retryButton)&&(identical(other.continueButton, _this.continueButton) || other.continueButton == _this.continueButton)&&(identical(other.submitButton, _this.submitButton) || other.submitButton == _this.submitButton));
}


@override
int get hashCode {
  final _this = this as RegistrationState;
  return Object.hash(runtimeType,_this.loadStatus,_this.data,_this.displayName,_this.submitStatus,_this.retryButton,_this.continueButton,_this.submitButton);
}

@override
String toString() {
  final _this = this as RegistrationState;
  return 'RegistrationState(loadStatus: ${_this.loadStatus}, data: ${_this.data}, displayName: ${_this.displayName}, submitStatus: ${_this.submitStatus}, retryButton: ${_this.retryButton}, continueButton: ${_this.continueButton}, submitButton: ${_this.submitButton})';
}


}

/// @nodoc
abstract mixin class $RegistrationStateCopyWith<$Res>  {
  factory $RegistrationStateCopyWith(RegistrationState value, $Res Function(RegistrationState) _then) = _$RegistrationStateCopyWithImpl;
@useResult
$Res call({
 StateStatus loadStatus, RegistrationData? data, String displayName, StateStatus submitStatus, ButtonStatus retryButton, ButtonStatus continueButton, ButtonStatus submitButton
});


$StateStatusCopyWith<$Res> get loadStatus;$StateStatusCopyWith<$Res> get submitStatus;

}
/// @nodoc
class _$RegistrationStateCopyWithImpl<$Res>
    implements $RegistrationStateCopyWith<$Res> {
  _$RegistrationStateCopyWithImpl(this._self, this._then);

  final RegistrationState _self;
  final $Res Function(RegistrationState) _then;

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loadStatus = null,Object? data = freezed,Object? displayName = null,Object? submitStatus = null,Object? retryButton = null,Object? continueButton = null,Object? submitButton = null,}) {
  return _then(RegistrationState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as RegistrationData?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,continueButton: null == continueButton ? _self.continueButton : continueButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,submitButton: null == submitButton ? _self.submitButton : submitButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}
/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get submitStatus {
  
  return $StateStatusCopyWith<$Res>(_self.submitStatus, (value) {
    return _then(_self.copyWith(submitStatus: value));
  });
}
}



/// @nodoc


class _RegistrationState implements RegistrationState {
  const _RegistrationState({this.loadStatus = const StateStatus.initial(), this.data, this.displayName = '', this.submitStatus = const StateStatus.initial(), this.retryButton = ButtonStatus.enabled, this.continueButton = ButtonStatus.disabled, this.submitButton = ButtonStatus.disabled});
  

/// Loading of the consents. An error keeps its failure while Retry runs.
@override@JsonKey() final  StateStatus loadStatus;
/// The consents and the ticked ones; set once loaded.
@override final  RegistrationData? data;
/// As typed.
@override@JsonKey() final  String displayName;
/// Creation of the account: the status of the profile step.
@override@JsonKey() final  StateStatus submitStatus;
/// Retry on the load error.
@override@JsonKey() final  ButtonStatus retryButton;
/// Continue on the consents step: enabled once every required consent
/// is ticked.
@override@JsonKey() final  ButtonStatus continueButton;
/// Create the account: enabled once the consents are loaded, disabled
/// once the account is created.
@override@JsonKey() final  ButtonStatus submitButton;

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegistrationStateCopyWith<_RegistrationState> get copyWith => __$RegistrationStateCopyWithImpl<_RegistrationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegistrationState&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.data, data) || other.data == data)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.submitStatus, submitStatus) || other.submitStatus == submitStatus)&&(identical(other.retryButton, retryButton) || other.retryButton == retryButton)&&(identical(other.continueButton, continueButton) || other.continueButton == continueButton)&&(identical(other.submitButton, submitButton) || other.submitButton == submitButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loadStatus,data,displayName,submitStatus,retryButton,continueButton,submitButton);
}

@override
String toString() {
    return 'RegistrationState(loadStatus: $loadStatus, data: $data, displayName: $displayName, submitStatus: $submitStatus, retryButton: $retryButton, continueButton: $continueButton, submitButton: $submitButton)';
}


}

/// @nodoc
abstract mixin class _$RegistrationStateCopyWith<$Res> implements $RegistrationStateCopyWith<$Res> {
  factory _$RegistrationStateCopyWith(_RegistrationState value, $Res Function(_RegistrationState) _then) = __$RegistrationStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus loadStatus, RegistrationData? data, String displayName, StateStatus submitStatus, ButtonStatus retryButton, ButtonStatus continueButton, ButtonStatus submitButton
});


@override $StateStatusCopyWith<$Res> get loadStatus;@override $StateStatusCopyWith<$Res> get submitStatus;

}
/// @nodoc
class __$RegistrationStateCopyWithImpl<$Res>
    implements _$RegistrationStateCopyWith<$Res> {
  __$RegistrationStateCopyWithImpl(this._self, this._then);

  final _RegistrationState _self;
  final $Res Function(_RegistrationState) _then;

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loadStatus = null,Object? data = freezed,Object? displayName = null,Object? submitStatus = null,Object? retryButton = null,Object? continueButton = null,Object? submitButton = null,}) {
  return _then(_RegistrationState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as RegistrationData?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,continueButton: null == continueButton ? _self.continueButton : continueButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,submitButton: null == submitButton ? _self.submitButton : submitButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get submitStatus {
  
  return $StateStatusCopyWith<$Res>(_self.submitStatus, (value) {
    return _then(_self.copyWith(submitStatus: value));
  });
}
}

// dart format on
