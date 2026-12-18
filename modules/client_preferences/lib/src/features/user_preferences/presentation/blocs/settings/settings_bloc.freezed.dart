// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SettingsEvent {

 String get languageCode;
/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsEventCopyWith<SettingsEvent> get copyWith => _$SettingsEventCopyWithImpl<SettingsEvent>(this as SettingsEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettingsEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsEvent&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode));
}


@override
int get hashCode {
  final _this = this as SettingsEvent;
  return Object.hash(runtimeType,_this.languageCode);
}

@override
String toString() {
  final _this = this as SettingsEvent;
  return 'SettingsEvent(languageCode: ${_this.languageCode})';
}


}

/// @nodoc
abstract mixin class $SettingsEventCopyWith<$Res>  {
  factory $SettingsEventCopyWith(SettingsEvent value, $Res Function(SettingsEvent) _then) = _$SettingsEventCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class _$SettingsEventCopyWithImpl<$Res>
    implements $SettingsEventCopyWith<$Res> {
  _$SettingsEventCopyWithImpl(this._self, this._then);

  final SettingsEvent _self;
  final $Res Function(SettingsEvent) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? languageCode = null,}) {
  return _then(_self.copyWith(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _Started implements SettingsEvent {
  const _Started({required this.languageCode});
  

@override final  String languageCode;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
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
    return 'SettingsEvent.started(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@override @useResult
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

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_Started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ConsentChanged implements SettingsEvent {
  const _ConsentChanged({required this.code, required this.granted, required this.languageCode});
  

 final  String code;
 final  bool granted;
@override final  String languageCode;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConsentChangedCopyWith<_ConsentChanged> get copyWith => __$ConsentChangedCopyWithImpl<_ConsentChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConsentChanged&&(identical(other.code, code) || other.code == code)&&(identical(other.granted, granted) || other.granted == granted)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,granted,languageCode);
}

@override
String toString() {
    return 'SettingsEvent.consentChanged(code: $code, granted: $granted, languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$ConsentChangedCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory _$ConsentChangedCopyWith(_ConsentChanged value, $Res Function(_ConsentChanged) _then) = __$ConsentChangedCopyWithImpl;
@override @useResult
$Res call({
 String code, bool granted, String languageCode
});




}
/// @nodoc
class __$ConsentChangedCopyWithImpl<$Res>
    implements _$ConsentChangedCopyWith<$Res> {
  __$ConsentChangedCopyWithImpl(this._self, this._then);

  final _ConsentChanged _self;
  final $Res Function(_ConsentChanged) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? granted = null,Object? languageCode = null,}) {
  return _then(_ConsentChanged(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as bool,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SettingsState {

 StateStatus get loadStatus;/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
 Failure? get loadFailure;/// The consents shown; null until loaded.
 List<Consent>? get consents;/// The codes of the consents being saved (their checkboxes are inert).
 Set<String> get saving;/// The last failed save; [failureSerial] tells a new one from the same.
 Failure? get saveFailure; int get failureSerial;
/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsStateCopyWith<SettingsState> get copyWith => _$SettingsStateCopyWithImpl<SettingsState>(this as SettingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsState&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&const DeepCollectionEquality().equals(other.consents, _this.consents)&&const DeepCollectionEquality().equals(other.saving, _this.saving)&&(identical(other.saveFailure, _this.saveFailure) || other.saveFailure == _this.saveFailure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial));
}


@override
int get hashCode {
  final _this = this as SettingsState;
  return Object.hash(runtimeType,_this.loadStatus,_this.loadFailure,const DeepCollectionEquality().hash(_this.consents),const DeepCollectionEquality().hash(_this.saving),_this.saveFailure,_this.failureSerial);
}

@override
String toString() {
  final _this = this as SettingsState;
  return 'SettingsState(loadStatus: ${_this.loadStatus}, loadFailure: ${_this.loadFailure}, consents: ${_this.consents}, saving: ${_this.saving}, saveFailure: ${_this.saveFailure}, failureSerial: ${_this.failureSerial})';
}


}

/// @nodoc
abstract mixin class $SettingsStateCopyWith<$Res>  {
  factory $SettingsStateCopyWith(SettingsState value, $Res Function(SettingsState) _then) = _$SettingsStateCopyWithImpl;
@useResult
$Res call({
 StateStatus loadStatus, Failure? loadFailure, List<Consent>? consents, Set<String> saving, Failure? saveFailure, int failureSerial
});


$StateStatusCopyWith<$Res> get loadStatus;

}
/// @nodoc
class _$SettingsStateCopyWithImpl<$Res>
    implements $SettingsStateCopyWith<$Res> {
  _$SettingsStateCopyWithImpl(this._self, this._then);

  final SettingsState _self;
  final $Res Function(SettingsState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loadStatus = null,Object? loadFailure = freezed,Object? consents = freezed,Object? saving = null,Object? saveFailure = freezed,Object? failureSerial = null,}) {
  return _then(SettingsState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,consents: freezed == consents ? _self.consents : consents // ignore: cast_nullable_to_non_nullable
as List<Consent>?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as Set<String>,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}
}



/// @nodoc


class _SettingsState implements SettingsState {
  const _SettingsState({this.loadStatus = const StateStatus.initial(), this.loadFailure,  List<Consent>? consents,  Set<String> saving = const <String>{}, this.saveFailure, this.failureSerial = 0}): _consents = consents,_saving = saving;
  

@override@JsonKey() final  StateStatus loadStatus;
/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
@override final  Failure? loadFailure;
/// The consents shown; null until loaded.
 final  List<Consent>? _consents;
/// The consents shown; null until loaded.
@override List<Consent>? get consents {
  final value = _consents;
  if (value == null) return null;
  if (_consents is EqualUnmodifiableListView) return _consents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The codes of the consents being saved (their checkboxes are inert).
 final  Set<String> _saving;
/// The codes of the consents being saved (their checkboxes are inert).
@override@JsonKey() Set<String> get saving {
  if (_saving is EqualUnmodifiableSetView) return _saving;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_saving);
}

/// The last failed save; [failureSerial] tells a new one from the same.
@override final  Failure? saveFailure;
@override@JsonKey() final  int failureSerial;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingsStateCopyWith<_SettingsState> get copyWith => __$SettingsStateCopyWithImpl<_SettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingsState&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&const DeepCollectionEquality().equals(other.consents, _consents)&&const DeepCollectionEquality().equals(other.saving, _saving)&&(identical(other.saveFailure, saveFailure) || other.saveFailure == saveFailure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loadStatus,loadFailure,const DeepCollectionEquality().hash(_consents),const DeepCollectionEquality().hash(_saving),saveFailure,failureSerial);
}

@override
String toString() {
    return 'SettingsState(loadStatus: $loadStatus, loadFailure: $loadFailure, consents: $consents, saving: $saving, saveFailure: $saveFailure, failureSerial: $failureSerial)';
}


}

/// @nodoc
abstract mixin class _$SettingsStateCopyWith<$Res> implements $SettingsStateCopyWith<$Res> {
  factory _$SettingsStateCopyWith(_SettingsState value, $Res Function(_SettingsState) _then) = __$SettingsStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus loadStatus, Failure? loadFailure, List<Consent>? consents, Set<String> saving, Failure? saveFailure, int failureSerial
});


@override $StateStatusCopyWith<$Res> get loadStatus;

}
/// @nodoc
class __$SettingsStateCopyWithImpl<$Res>
    implements _$SettingsStateCopyWith<$Res> {
  __$SettingsStateCopyWithImpl(this._self, this._then);

  final _SettingsState _self;
  final $Res Function(_SettingsState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loadStatus = null,Object? loadFailure = freezed,Object? consents = freezed,Object? saving = null,Object? saveFailure = freezed,Object? failureSerial = null,}) {
  return _then(_SettingsState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,consents: freezed == consents ? _self._consents : consents // ignore: cast_nullable_to_non_nullable
as List<Consent>?,saving: null == saving ? _self._saving : saving // ignore: cast_nullable_to_non_nullable
as Set<String>,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}
}

// dart format on
