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
  const _ChangeRequested({required this.kind, required this.editorTitle});
  

 final  PhotoKind kind;
 final  String editorTitle;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangeRequestedCopyWith<_ChangeRequested> get copyWith => __$ChangeRequestedCopyWithImpl<_ChangeRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChangeRequested&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.editorTitle, editorTitle) || other.editorTitle == editorTitle));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,editorTitle);
}

@override
String toString() {
    return 'ProfilePhotosEvent.changeRequested(kind: $kind, editorTitle: $editorTitle)';
}


}

/// @nodoc
abstract mixin class _$ChangeRequestedCopyWith<$Res> implements $ProfilePhotosEventCopyWith<$Res> {
  factory _$ChangeRequestedCopyWith(_ChangeRequested value, $Res Function(_ChangeRequested) _then) = __$ChangeRequestedCopyWithImpl;
@useResult
$Res call({
 PhotoKind kind, String editorTitle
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
@pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? editorTitle = null,}) {
  return _then(_ChangeRequested(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PhotoKind,editorTitle: null == editorTitle ? _self.editorTitle : editorTitle // ignore: cast_nullable_to_non_nullable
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
  const _RemoveRequested({required this.kind, required this.mediaId});
  

 final  PhotoKind kind;
 final  String? mediaId;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemoveRequestedCopyWith<_RemoveRequested> get copyWith => __$RemoveRequestedCopyWithImpl<_RemoveRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemoveRequested&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.mediaId, mediaId) || other.mediaId == mediaId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,mediaId);
}

@override
String toString() {
    return 'ProfilePhotosEvent.removeRequested(kind: $kind, mediaId: $mediaId)';
}


}

/// @nodoc
abstract mixin class _$RemoveRequestedCopyWith<$Res> implements $ProfilePhotosEventCopyWith<$Res> {
  factory _$RemoveRequestedCopyWith(_RemoveRequested value, $Res Function(_RemoveRequested) _then) = __$RemoveRequestedCopyWithImpl;
@useResult
$Res call({
 PhotoKind kind, String? mediaId
});




}
/// @nodoc
class __$RemoveRequestedCopyWithImpl<$Res>
    implements _$RemoveRequestedCopyWith<$Res> {
  __$RemoveRequestedCopyWithImpl(this._self, this._then);

  final _RemoveRequested _self;
  final $Res Function(_RemoveRequested) _then;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? mediaId = freezed,}) {
  return _then(_RemoveRequested(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PhotoKind,mediaId: freezed == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _UndoRequested implements ProfilePhotosEvent {
  const _UndoRequested({required this.kind, required this.mediaId});
  

 final  PhotoKind kind;
 final  String mediaId;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UndoRequestedCopyWith<_UndoRequested> get copyWith => __$UndoRequestedCopyWithImpl<_UndoRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UndoRequested&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.mediaId, mediaId) || other.mediaId == mediaId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,mediaId);
}

@override
String toString() {
    return 'ProfilePhotosEvent.undoRequested(kind: $kind, mediaId: $mediaId)';
}


}

/// @nodoc
abstract mixin class _$UndoRequestedCopyWith<$Res> implements $ProfilePhotosEventCopyWith<$Res> {
  factory _$UndoRequestedCopyWith(_UndoRequested value, $Res Function(_UndoRequested) _then) = __$UndoRequestedCopyWithImpl;
@useResult
$Res call({
 PhotoKind kind, String mediaId
});




}
/// @nodoc
class __$UndoRequestedCopyWithImpl<$Res>
    implements _$UndoRequestedCopyWith<$Res> {
  __$UndoRequestedCopyWithImpl(this._self, this._then);

  final _UndoRequested _self;
  final $Res Function(_UndoRequested) _then;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? mediaId = null,}) {
  return _then(_UndoRequested(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PhotoKind,mediaId: null == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _DescribeRequested implements ProfilePhotosEvent {
  const _DescribeRequested({required this.mediaId, required this.text});
  

 final  String mediaId;
 final  String text;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DescribeRequestedCopyWith<_DescribeRequested> get copyWith => __$DescribeRequestedCopyWithImpl<_DescribeRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DescribeRequested&&(identical(other.mediaId, mediaId) || other.mediaId == mediaId)&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mediaId,text);
}

@override
String toString() {
    return 'ProfilePhotosEvent.describeRequested(mediaId: $mediaId, text: $text)';
}


}

/// @nodoc
abstract mixin class _$DescribeRequestedCopyWith<$Res> implements $ProfilePhotosEventCopyWith<$Res> {
  factory _$DescribeRequestedCopyWith(_DescribeRequested value, $Res Function(_DescribeRequested) _then) = __$DescribeRequestedCopyWithImpl;
@useResult
$Res call({
 String mediaId, String text
});




}
/// @nodoc
class __$DescribeRequestedCopyWithImpl<$Res>
    implements _$DescribeRequestedCopyWith<$Res> {
  __$DescribeRequestedCopyWithImpl(this._self, this._then);

  final _DescribeRequested _self;
  final $Res Function(_DescribeRequested) _then;

/// Create a copy of ProfilePhotosEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mediaId = null,Object? text = null,}) {
  return _then(_DescribeRequested(
mediaId: null == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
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
mixin _$PhotoOutcome {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoOutcome);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoOutcome()';
}


}

/// @nodoc
class $PhotoOutcomeCopyWith<$Res>  {
$PhotoOutcomeCopyWith(PhotoOutcome _, $Res Function(PhotoOutcome) __);
}



/// @nodoc


class PhotoUpdated implements PhotoOutcome {
  const PhotoUpdated(this.kind);
  

 final  PhotoKind kind;

/// Create a copy of PhotoOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoUpdatedCopyWith<PhotoUpdated> get copyWith => _$PhotoUpdatedCopyWithImpl<PhotoUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoUpdated&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind);
}

@override
String toString() {
    return 'PhotoOutcome.updated(kind: $kind)';
}


}

/// @nodoc
abstract mixin class $PhotoUpdatedCopyWith<$Res> implements $PhotoOutcomeCopyWith<$Res> {
  factory $PhotoUpdatedCopyWith(PhotoUpdated value, $Res Function(PhotoUpdated) _then) = _$PhotoUpdatedCopyWithImpl;
@useResult
$Res call({
 PhotoKind kind
});




}
/// @nodoc
class _$PhotoUpdatedCopyWithImpl<$Res>
    implements $PhotoUpdatedCopyWith<$Res> {
  _$PhotoUpdatedCopyWithImpl(this._self, this._then);

  final PhotoUpdated _self;
  final $Res Function(PhotoUpdated) _then;

/// Create a copy of PhotoOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? kind = null,}) {
  return _then(PhotoUpdated(
null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PhotoKind,
  ));
}


}

/// @nodoc


class PhotoRemoved implements PhotoOutcome {
  const PhotoRemoved(this.kind, this.mediaId);
  

 final  PhotoKind kind;
 final  String? mediaId;

/// Create a copy of PhotoOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoRemovedCopyWith<PhotoRemoved> get copyWith => _$PhotoRemovedCopyWithImpl<PhotoRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoRemoved&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.mediaId, mediaId) || other.mediaId == mediaId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,mediaId);
}

@override
String toString() {
    return 'PhotoOutcome.removed(kind: $kind, mediaId: $mediaId)';
}


}

/// @nodoc
abstract mixin class $PhotoRemovedCopyWith<$Res> implements $PhotoOutcomeCopyWith<$Res> {
  factory $PhotoRemovedCopyWith(PhotoRemoved value, $Res Function(PhotoRemoved) _then) = _$PhotoRemovedCopyWithImpl;
@useResult
$Res call({
 PhotoKind kind, String? mediaId
});




}
/// @nodoc
class _$PhotoRemovedCopyWithImpl<$Res>
    implements $PhotoRemovedCopyWith<$Res> {
  _$PhotoRemovedCopyWithImpl(this._self, this._then);

  final PhotoRemoved _self;
  final $Res Function(PhotoRemoved) _then;

/// Create a copy of PhotoOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? mediaId = freezed,}) {
  return _then(PhotoRemoved(
null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PhotoKind,freezed == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class PhotoDescribed implements PhotoOutcome {
  const PhotoDescribed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoDescribed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoOutcome.described()';
}


}




/// @nodoc


class PhotoAccessDenied implements PhotoOutcome {
  const PhotoAccessDenied();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoAccessDenied);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoOutcome.accessDenied()';
}


}




/// @nodoc


class PhotoFailed implements PhotoOutcome {
  const PhotoFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of PhotoOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoFailedCopyWith<PhotoFailed> get copyWith => _$PhotoFailedCopyWithImpl<PhotoFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'PhotoOutcome.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PhotoFailedCopyWith<$Res> implements $PhotoOutcomeCopyWith<$Res> {
  factory $PhotoFailedCopyWith(PhotoFailed value, $Res Function(PhotoFailed) _then) = _$PhotoFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});




}
/// @nodoc
class _$PhotoFailedCopyWithImpl<$Res>
    implements $PhotoFailedCopyWith<$Res> {
  _$PhotoFailedCopyWithImpl(this._self, this._then);

  final PhotoFailed _self;
  final $Res Function(PhotoFailed) _then;

/// Create a copy of PhotoOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PhotoFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}


}

/// @nodoc
mixin _$ProfilePhotosState {

/// The photo being uploaded; its progress shows over it.
 PhotoKind? get uploading;/// Share (0..1) of the bytes sent, null before the first byte.
 double? get progress;/// The description is being saved: Save of the description sheet shows
/// its loading state.
 bool get describing;/// Photos removed, shown as missing at once (initials, mountain cover).
 Set<PhotoKind> get hidden;/// The last result; [outcomeSerial] tells a new one from the same.
 PhotoOutcome? get outcome; int get outcomeSerial;
/// Create a copy of ProfilePhotosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfilePhotosStateCopyWith<ProfilePhotosState> get copyWith => _$ProfilePhotosStateCopyWithImpl<ProfilePhotosState>(this as ProfilePhotosState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfilePhotosState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfilePhotosState&&(identical(other.uploading, _this.uploading) || other.uploading == _this.uploading)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&(identical(other.describing, _this.describing) || other.describing == _this.describing)&&const DeepCollectionEquality().equals(other.hidden, _this.hidden)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.outcomeSerial, _this.outcomeSerial) || other.outcomeSerial == _this.outcomeSerial));
}


@override
int get hashCode {
  final _this = this as ProfilePhotosState;
  return Object.hash(runtimeType,_this.uploading,_this.progress,_this.describing,const DeepCollectionEquality().hash(_this.hidden),_this.outcome,_this.outcomeSerial);
}

@override
String toString() {
  final _this = this as ProfilePhotosState;
  return 'ProfilePhotosState(uploading: ${_this.uploading}, progress: ${_this.progress}, describing: ${_this.describing}, hidden: ${_this.hidden}, outcome: ${_this.outcome}, outcomeSerial: ${_this.outcomeSerial})';
}


}

/// @nodoc
abstract mixin class $ProfilePhotosStateCopyWith<$Res>  {
  factory $ProfilePhotosStateCopyWith(ProfilePhotosState value, $Res Function(ProfilePhotosState) _then) = _$ProfilePhotosStateCopyWithImpl;
@useResult
$Res call({
 PhotoKind? uploading, double? progress, bool describing, Set<PhotoKind> hidden, PhotoOutcome? outcome, int outcomeSerial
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
@pragma('vm:prefer-inline') @override $Res call({Object? uploading = freezed,Object? progress = freezed,Object? describing = null,Object? hidden = null,Object? outcome = freezed,Object? outcomeSerial = null,}) {
  return _then(ProfilePhotosState(
uploading: freezed == uploading ? _self.uploading : uploading // ignore: cast_nullable_to_non_nullable
as PhotoKind?,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double?,describing: null == describing ? _self.describing : describing // ignore: cast_nullable_to_non_nullable
as bool,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as Set<PhotoKind>,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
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
  const _ProfilePhotosState({this.uploading, this.progress, this.describing = false,  Set<PhotoKind> hidden = const <PhotoKind>{}, this.outcome, this.outcomeSerial = 0}): _hidden = hidden;
  

/// The photo being uploaded; its progress shows over it.
@override final  PhotoKind? uploading;
/// Share (0..1) of the bytes sent, null before the first byte.
@override final  double? progress;
/// The description is being saved: Save of the description sheet shows
/// its loading state.
@override@JsonKey() final  bool describing;
/// Photos removed, shown as missing at once (initials, mountain cover).
 final  Set<PhotoKind> _hidden;
/// Photos removed, shown as missing at once (initials, mountain cover).
@override@JsonKey() Set<PhotoKind> get hidden {
  if (_hidden is EqualUnmodifiableSetView) return _hidden;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_hidden);
}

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfilePhotosState&&(identical(other.uploading, uploading) || other.uploading == uploading)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.describing, describing) || other.describing == describing)&&const DeepCollectionEquality().equals(other.hidden, _hidden)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.outcomeSerial, outcomeSerial) || other.outcomeSerial == outcomeSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uploading,progress,describing,const DeepCollectionEquality().hash(_hidden),outcome,outcomeSerial);
}

@override
String toString() {
    return 'ProfilePhotosState(uploading: $uploading, progress: $progress, describing: $describing, hidden: $hidden, outcome: $outcome, outcomeSerial: $outcomeSerial)';
}


}

/// @nodoc
abstract mixin class _$ProfilePhotosStateCopyWith<$Res> implements $ProfilePhotosStateCopyWith<$Res> {
  factory _$ProfilePhotosStateCopyWith(_ProfilePhotosState value, $Res Function(_ProfilePhotosState) _then) = __$ProfilePhotosStateCopyWithImpl;
@override @useResult
$Res call({
 PhotoKind? uploading, double? progress, bool describing, Set<PhotoKind> hidden, PhotoOutcome? outcome, int outcomeSerial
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
@override @pragma('vm:prefer-inline') $Res call({Object? uploading = freezed,Object? progress = freezed,Object? describing = null,Object? hidden = null,Object? outcome = freezed,Object? outcomeSerial = null,}) {
  return _then(_ProfilePhotosState(
uploading: freezed == uploading ? _self.uploading : uploading // ignore: cast_nullable_to_non_nullable
as PhotoKind?,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double?,describing: null == describing ? _self.describing : describing // ignore: cast_nullable_to_non_nullable
as bool,hidden: null == hidden ? _self._hidden : hidden // ignore: cast_nullable_to_non_nullable
as Set<PhotoKind>,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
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
