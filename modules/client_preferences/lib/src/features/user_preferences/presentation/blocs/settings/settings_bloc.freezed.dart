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





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SettingsEvent()';
}


}

/// @nodoc
class $SettingsEventCopyWith<$Res>  {
$SettingsEventCopyWith(SettingsEvent _, $Res Function(SettingsEvent) __);
}



/// @nodoc


class _Started implements SettingsEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SettingsEvent.started()';
}


}




/// @nodoc


class _FeedChanged implements SettingsEvent {
  const _FeedChanged({required this.personalized});
  

 final  bool personalized;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedChangedCopyWith<_FeedChanged> get copyWith => __$FeedChangedCopyWithImpl<_FeedChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedChanged&&(identical(other.personalized, personalized) || other.personalized == personalized));
}


@override
int get hashCode {
    return Object.hash(runtimeType,personalized);
}

@override
String toString() {
    return 'SettingsEvent.feedChanged(personalized: $personalized)';
}


}

/// @nodoc
abstract mixin class _$FeedChangedCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory _$FeedChangedCopyWith(_FeedChanged value, $Res Function(_FeedChanged) _then) = __$FeedChangedCopyWithImpl;
@useResult
$Res call({
 bool personalized
});




}
/// @nodoc
class __$FeedChangedCopyWithImpl<$Res>
    implements _$FeedChangedCopyWith<$Res> {
  __$FeedChangedCopyWithImpl(this._self, this._then);

  final _FeedChanged _self;
  final $Res Function(_FeedChanged) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? personalized = null,}) {
  return _then(_FeedChanged(
personalized: null == personalized ? _self.personalized : personalized // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _ConsentChanged implements SettingsEvent {
  const _ConsentChanged({required this.kind, required this.granted});
  

 final  ConsentKind kind;
 final  bool granted;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConsentChangedCopyWith<_ConsentChanged> get copyWith => __$ConsentChangedCopyWithImpl<_ConsentChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConsentChanged&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.granted, granted) || other.granted == granted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,granted);
}

@override
String toString() {
    return 'SettingsEvent.consentChanged(kind: $kind, granted: $granted)';
}


}

/// @nodoc
abstract mixin class _$ConsentChangedCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory _$ConsentChangedCopyWith(_ConsentChanged value, $Res Function(_ConsentChanged) _then) = __$ConsentChangedCopyWithImpl;
@useResult
$Res call({
 ConsentKind kind, bool granted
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
@pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? granted = null,}) {
  return _then(_ConsentChanged(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ConsentKind,granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$SettingsState {

 StateStatus get loadStatus;/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
 Failure? get loadFailure;/// The values shown; null until loaded.
 SettingsData? get data;/// The change being saved (the control is inert meanwhile).
 Set<SettingsChange> get saving;/// The last failed save; [failureSerial] tells a new one from the same.
 Failure? get saveFailure; int get failureSerial;
/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsStateCopyWith<SettingsState> get copyWith => _$SettingsStateCopyWithImpl<SettingsState>(this as SettingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsState&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.data, _this.data) || other.data == _this.data)&&const DeepCollectionEquality().equals(other.saving, _this.saving)&&(identical(other.saveFailure, _this.saveFailure) || other.saveFailure == _this.saveFailure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial));
}


@override
int get hashCode {
  final _this = this as SettingsState;
  return Object.hash(runtimeType,_this.loadStatus,_this.loadFailure,_this.data,const DeepCollectionEquality().hash(_this.saving),_this.saveFailure,_this.failureSerial);
}

@override
String toString() {
  final _this = this as SettingsState;
  return 'SettingsState(loadStatus: ${_this.loadStatus}, loadFailure: ${_this.loadFailure}, data: ${_this.data}, saving: ${_this.saving}, saveFailure: ${_this.saveFailure}, failureSerial: ${_this.failureSerial})';
}


}

/// @nodoc
abstract mixin class $SettingsStateCopyWith<$Res>  {
  factory $SettingsStateCopyWith(SettingsState value, $Res Function(SettingsState) _then) = _$SettingsStateCopyWithImpl;
@useResult
$Res call({
 StateStatus loadStatus, Failure? loadFailure, SettingsData? data, Set<SettingsChange> saving, Failure? saveFailure, int failureSerial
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
@pragma('vm:prefer-inline') @override $Res call({Object? loadStatus = null,Object? loadFailure = freezed,Object? data = freezed,Object? saving = null,Object? saveFailure = freezed,Object? failureSerial = null,}) {
  return _then(SettingsState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SettingsData?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as Set<SettingsChange>,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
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
  const _SettingsState({this.loadStatus = const StateStatus.initial(), this.loadFailure, this.data,  Set<SettingsChange> saving = const <SettingsChange>{}, this.saveFailure, this.failureSerial = 0}): _saving = saving;
  

@override@JsonKey() final  StateStatus loadStatus;
/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
@override final  Failure? loadFailure;
/// The values shown; null until loaded.
@override final  SettingsData? data;
/// The change being saved (the control is inert meanwhile).
 final  Set<SettingsChange> _saving;
/// The change being saved (the control is inert meanwhile).
@override@JsonKey() Set<SettingsChange> get saving {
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingsState&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.saving, _saving)&&(identical(other.saveFailure, saveFailure) || other.saveFailure == saveFailure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loadStatus,loadFailure,data,const DeepCollectionEquality().hash(_saving),saveFailure,failureSerial);
}

@override
String toString() {
    return 'SettingsState(loadStatus: $loadStatus, loadFailure: $loadFailure, data: $data, saving: $saving, saveFailure: $saveFailure, failureSerial: $failureSerial)';
}


}

/// @nodoc
abstract mixin class _$SettingsStateCopyWith<$Res> implements $SettingsStateCopyWith<$Res> {
  factory _$SettingsStateCopyWith(_SettingsState value, $Res Function(_SettingsState) _then) = __$SettingsStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus loadStatus, Failure? loadFailure, SettingsData? data, Set<SettingsChange> saving, Failure? saveFailure, int failureSerial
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
@override @pragma('vm:prefer-inline') $Res call({Object? loadStatus = null,Object? loadFailure = freezed,Object? data = freezed,Object? saving = null,Object? saveFailure = freezed,Object? failureSerial = null,}) {
  return _then(_SettingsState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SettingsData?,saving: null == saving ? _self._saving : saving // ignore: cast_nullable_to_non_nullable
as Set<SettingsChange>,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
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
