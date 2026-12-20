// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_photos_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfilePhotosEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfilePhotosEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfilePhotosEvent()';
}


}

/// @nodoc
class $ProfilePhotosEventCopyWith<$Res>  {
$ProfilePhotosEventCopyWith(ProfilePhotosEvent _, $Res Function(ProfilePhotosEvent) __);
}



/// @nodoc


class _ChangeRequested implements ProfilePhotosEvent {
  const _ChangeRequested({required this.source, required this.editorTitle});
  

 final  PhotoSource source;
 final  String editorTitle;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangeRequestedCopyWith<_ChangeRequested> get copyWith => __$ChangeRequestedCopyWithImpl<_ChangeRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChangeRequested&&(identical(other.source, source) || other.source == source)&&(identical(other.editorTitle, editorTitle) || other.editorTitle == editorTitle));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,editorTitle);
}

@override
String toString() {
    return 'ProfilePhotosEvent.changeRequested(source: $source, editorTitle: $editorTitle)';
}


}

/// @nodoc
abstract mixin class _$ChangeRequestedCopyWith<$Res> implements $ProfilePhotosEventCopyWith<$Res> {
  factory _$ChangeRequestedCopyWith(_ChangeRequested value, $Res Function(_ChangeRequested) _then) = __$ChangeRequestedCopyWithImpl;
@useResult
$Res call({
 PhotoSource source, String editorTitle
});




}
/// @nodoc
class __$ChangeRequestedCopyWithImpl<$Res>
    implements _$ChangeRequestedCopyWith<$Res> {
  __$ChangeRequestedCopyWithImpl(this._self, this._then);

  final _ChangeRequested _self;
  final $Res Function(_ChangeRequested) _then;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? source = null,Object? editorTitle = null,}) {
  return _then(_ChangeRequested(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PhotoSource,editorTitle: null == editorTitle ? _self.editorTitle : editorTitle // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _Progressed implements ProfilePhotosEvent {
  const _Progressed(this.progress);
  

 final  double progress;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgressedCopyWith<_Progressed> get copyWith => __$ProgressedCopyWithImpl<_Progressed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Progressed&&(identical(other.progress, progress) || other.progress == progress));
}


@override
int get hashCode {
    return Object.hash(runtimeType,progress);
}

@override
String toString() {
    return 'ProfilePhotosEvent.progressed(progress: $progress)';
}


}

/// @nodoc
abstract mixin class _$ProgressedCopyWith<$Res> implements $ProfilePhotosEventCopyWith<$Res> {
  factory _$ProgressedCopyWith(_Progressed value, $Res Function(_Progressed) _then) = __$ProgressedCopyWithImpl;
@useResult
$Res call({
 double progress
});




}
/// @nodoc
class __$ProgressedCopyWithImpl<$Res>
    implements _$ProgressedCopyWith<$Res> {
  __$ProgressedCopyWithImpl(this._self, this._then);

  final _Progressed _self;
  final $Res Function(_Progressed) _then;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? progress = null,}) {
  return _then(_Progressed(
null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class _RemoveRequested implements ProfilePhotosEvent {
  const _RemoveRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemoveRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfilePhotosEvent.removeRequested()';
}


}




/// @nodoc


class _SettingsRequested implements ProfilePhotosEvent {
  const _SettingsRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingsRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfilePhotosEvent.settingsRequested()';
}


}




/// @nodoc
mixin _$ProfilePhotosState {

/// "Change photo": loading while the photo is picked and uploaded.
 ButtonStatus get changeButton;/// "Remove photo": loading while the removal runs.
 ButtonStatus get removeButton;/// Share (0..1) of the bytes sent, null before the first byte.
 double? get progress;/// The photo was removed, shown as missing at once (initials).
 bool get hidden;/// The last result; [outcomeSerial] tells a new one from the same.
 PhotoOutcome? get outcome; int get outcomeSerial;
/// Create a copy of ProfilePhotosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfilePhotosStateCopyWith<ProfilePhotosState> get copyWith => _$ProfilePhotosStateCopyWithImpl<ProfilePhotosState>(this as ProfilePhotosState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfilePhotosState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfilePhotosState&&(identical(other.changeButton, _this.changeButton) || other.changeButton == _this.changeButton)&&(identical(other.removeButton, _this.removeButton) || other.removeButton == _this.removeButton)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.outcomeSerial, _this.outcomeSerial) || other.outcomeSerial == _this.outcomeSerial));
}


@override
int get hashCode {
  final _this = this as ProfilePhotosState;
  return Object.hash(runtimeType,_this.changeButton,_this.removeButton,_this.progress,_this.hidden,_this.outcome,_this.outcomeSerial);
}

@override
String toString() {
  final _this = this as ProfilePhotosState;
  return 'ProfilePhotosState(changeButton: ${_this.changeButton}, removeButton: ${_this.removeButton}, progress: ${_this.progress}, hidden: ${_this.hidden}, outcome: ${_this.outcome}, outcomeSerial: ${_this.outcomeSerial})';
}


}

/// @nodoc
abstract mixin class $ProfilePhotosStateCopyWith<$Res>  {
  factory $ProfilePhotosStateCopyWith(ProfilePhotosState value, $Res Function(ProfilePhotosState) _then) = _$ProfilePhotosStateCopyWithImpl;
@useResult
$Res call({
 ButtonStatus changeButton, ButtonStatus removeButton, double? progress, bool hidden, PhotoOutcome? outcome, int outcomeSerial
});


$PhotoOutcomeCopyWith<$Res>? get outcome;

}
/// @nodoc
class _$ProfilePhotosStateCopyWithImpl<$Res>
    implements $ProfilePhotosStateCopyWith<$Res> {
  _$ProfilePhotosStateCopyWithImpl(this._self, this._then);

  final ProfilePhotosState _self;
  final $Res Function(ProfilePhotosState) _then;

/// Create a copy of ProfilePhotosState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? changeButton = null,Object? removeButton = null,Object? progress = freezed,Object? hidden = null,Object? outcome = freezed,Object? outcomeSerial = null,}) {
  return _then(ProfilePhotosState(
changeButton: null == changeButton ? _self.changeButton : changeButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,removeButton: null == removeButton ? _self.removeButton : removeButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as PhotoOutcome?,outcomeSerial: null == outcomeSerial ? _self.outcomeSerial : outcomeSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ProfilePhotosState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoOutcomeCopyWith<$Res>? get outcome {
    if (_self.outcome == null) {
    return null;
  }

  return $PhotoOutcomeCopyWith<$Res>(_self.outcome!, (value) {
    return _then(_self.copyWith(outcome: value));
  });
}
}



/// @nodoc


class _ProfilePhotosState implements ProfilePhotosState {
  const _ProfilePhotosState({this.changeButton = ButtonStatus.enabled, this.removeButton = ButtonStatus.enabled, this.progress, this.hidden = false, this.outcome, this.outcomeSerial = 0});
  

/// "Change photo": loading while the photo is picked and uploaded.
@override@JsonKey() final  ButtonStatus changeButton;
/// "Remove photo": loading while the removal runs.
@override@JsonKey() final  ButtonStatus removeButton;
/// Share (0..1) of the bytes sent, null before the first byte.
@override final  double? progress;
/// The photo was removed, shown as missing at once (initials).
@override@JsonKey() final  bool hidden;
/// The last result; [outcomeSerial] tells a new one from the same.
@override final  PhotoOutcome? outcome;
@override@JsonKey() final  int outcomeSerial;

/// Create a copy of ProfilePhotosState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfilePhotosStateCopyWith<_ProfilePhotosState> get copyWith => __$ProfilePhotosStateCopyWithImpl<_ProfilePhotosState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfilePhotosState&&(identical(other.changeButton, changeButton) || other.changeButton == changeButton)&&(identical(other.removeButton, removeButton) || other.removeButton == removeButton)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.outcomeSerial, outcomeSerial) || other.outcomeSerial == outcomeSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,changeButton,removeButton,progress,hidden,outcome,outcomeSerial);
}

@override
String toString() {
    return 'ProfilePhotosState(changeButton: $changeButton, removeButton: $removeButton, progress: $progress, hidden: $hidden, outcome: $outcome, outcomeSerial: $outcomeSerial)';
}


}

/// @nodoc
abstract mixin class _$ProfilePhotosStateCopyWith<$Res> implements $ProfilePhotosStateCopyWith<$Res> {
  factory _$ProfilePhotosStateCopyWith(_ProfilePhotosState value, $Res Function(_ProfilePhotosState) _then) = __$ProfilePhotosStateCopyWithImpl;
@override @useResult
$Res call({
 ButtonStatus changeButton, ButtonStatus removeButton, double? progress, bool hidden, PhotoOutcome? outcome, int outcomeSerial
});


@override $PhotoOutcomeCopyWith<$Res>? get outcome;

}
/// @nodoc
class __$ProfilePhotosStateCopyWithImpl<$Res>
    implements _$ProfilePhotosStateCopyWith<$Res> {
  __$ProfilePhotosStateCopyWithImpl(this._self, this._then);

  final _ProfilePhotosState _self;
  final $Res Function(_ProfilePhotosState) _then;

/// Create a copy of ProfilePhotosState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? changeButton = null,Object? removeButton = null,Object? progress = freezed,Object? hidden = null,Object? outcome = freezed,Object? outcomeSerial = null,}) {
  return _then(_ProfilePhotosState(
changeButton: null == changeButton ? _self.changeButton : changeButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,removeButton: null == removeButton ? _self.removeButton : removeButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as PhotoOutcome?,outcomeSerial: null == outcomeSerial ? _self.outcomeSerial : outcomeSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ProfilePhotosState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoOutcomeCopyWith<$Res>? get outcome {
    if (_self.outcome == null) {
    return null;
  }

  return $PhotoOutcomeCopyWith<$Res>(_self.outcome!, (value) {
    return _then(_self.copyWith(outcome: value));
  });
}
}

// dart format on
