// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_action_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestActionEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestActionEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestActionEvent()';
}


}

/// @nodoc
class $RequestActionEventCopyWith<$Res>  {
$RequestActionEventCopyWith(RequestActionEvent _, $Res Function(RequestActionEvent) __);
}



/// @nodoc


class _CancelRequested implements RequestActionEvent {
  const _CancelRequested(this.eventId);
  

 final  String eventId;

/// Create a copy of RequestActionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancelRequestedCopyWith<_CancelRequested> get copyWith => __$CancelRequestedCopyWithImpl<_CancelRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancelRequested&&(identical(other.eventId, eventId) || other.eventId == eventId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,eventId);
}

@override
String toString() {
    return 'RequestActionEvent.cancelRequested(eventId: $eventId)';
}


}

/// @nodoc
abstract mixin class _$CancelRequestedCopyWith<$Res> implements $RequestActionEventCopyWith<$Res> {
  factory _$CancelRequestedCopyWith(_CancelRequested value, $Res Function(_CancelRequested) _then) = __$CancelRequestedCopyWithImpl;
@useResult
$Res call({
 String eventId
});




}
/// @nodoc
class __$CancelRequestedCopyWithImpl<$Res>
    implements _$CancelRequestedCopyWith<$Res> {
  __$CancelRequestedCopyWithImpl(this._self, this._then);

  final _CancelRequested _self;
  final $Res Function(_CancelRequested) _then;

/// Create a copy of RequestActionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? eventId = null,}) {
  return _then(_CancelRequested(
null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _DownloadRequested implements RequestActionEvent {
  const _DownloadRequested(this.exportId);
  

 final  String exportId;

/// Create a copy of RequestActionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DownloadRequestedCopyWith<_DownloadRequested> get copyWith => __$DownloadRequestedCopyWithImpl<_DownloadRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DownloadRequested&&(identical(other.exportId, exportId) || other.exportId == exportId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,exportId);
}

@override
String toString() {
    return 'RequestActionEvent.downloadRequested(exportId: $exportId)';
}


}

/// @nodoc
abstract mixin class _$DownloadRequestedCopyWith<$Res> implements $RequestActionEventCopyWith<$Res> {
  factory _$DownloadRequestedCopyWith(_DownloadRequested value, $Res Function(_DownloadRequested) _then) = __$DownloadRequestedCopyWithImpl;
@useResult
$Res call({
 String exportId
});




}
/// @nodoc
class __$DownloadRequestedCopyWithImpl<$Res>
    implements _$DownloadRequestedCopyWith<$Res> {
  __$DownloadRequestedCopyWithImpl(this._self, this._then);

  final _DownloadRequested _self;
  final $Res Function(_DownloadRequested) _then;

/// Create a copy of RequestActionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? exportId = null,}) {
  return _then(_DownloadRequested(
null == exportId ? _self.exportId : exportId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$RequestActionState {

 StateStatus get status;/// The action that runs; its button shows the loading state.
 RequestActionKind? get running;/// The last action changed the request, so the screen reads it again.
 bool get requestChanged;
/// Create a copy of RequestActionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestActionStateCopyWith<RequestActionState> get copyWith => _$RequestActionStateCopyWithImpl<RequestActionState>(this as RequestActionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestActionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestActionState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.running, _this.running) || other.running == _this.running)&&(identical(other.requestChanged, _this.requestChanged) || other.requestChanged == _this.requestChanged));
}


@override
int get hashCode {
  final _this = this as RequestActionState;
  return Object.hash(runtimeType,_this.status,_this.running,_this.requestChanged);
}

@override
String toString() {
  final _this = this as RequestActionState;
  return 'RequestActionState(status: ${_this.status}, running: ${_this.running}, requestChanged: ${_this.requestChanged})';
}


}

/// @nodoc
abstract mixin class $RequestActionStateCopyWith<$Res>  {
  factory $RequestActionStateCopyWith(RequestActionState value, $Res Function(RequestActionState) _then) = _$RequestActionStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, RequestActionKind? running, bool requestChanged
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$RequestActionStateCopyWithImpl<$Res>
    implements $RequestActionStateCopyWith<$Res> {
  _$RequestActionStateCopyWithImpl(this._self, this._then);

  final RequestActionState _self;
  final $Res Function(RequestActionState) _then;

/// Create a copy of RequestActionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? running = freezed,Object? requestChanged = null,}) {
  return _then(RequestActionState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,running: freezed == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as RequestActionKind?,requestChanged: null == requestChanged ? _self.requestChanged : requestChanged // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of RequestActionState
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


class _RequestActionState implements RequestActionState {
  const _RequestActionState({this.status = const StateStatus.initial(), this.running, this.requestChanged = false});
  

@override@JsonKey() final  StateStatus status;
/// The action that runs; its button shows the loading state.
@override final  RequestActionKind? running;
/// The last action changed the request, so the screen reads it again.
@override@JsonKey() final  bool requestChanged;

/// Create a copy of RequestActionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestActionStateCopyWith<_RequestActionState> get copyWith => __$RequestActionStateCopyWithImpl<_RequestActionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestActionState&&(identical(other.status, status) || other.status == status)&&(identical(other.running, running) || other.running == running)&&(identical(other.requestChanged, requestChanged) || other.requestChanged == requestChanged));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,running,requestChanged);
}

@override
String toString() {
    return 'RequestActionState(status: $status, running: $running, requestChanged: $requestChanged)';
}


}

/// @nodoc
abstract mixin class _$RequestActionStateCopyWith<$Res> implements $RequestActionStateCopyWith<$Res> {
  factory _$RequestActionStateCopyWith(_RequestActionState value, $Res Function(_RequestActionState) _then) = __$RequestActionStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, RequestActionKind? running, bool requestChanged
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$RequestActionStateCopyWithImpl<$Res>
    implements _$RequestActionStateCopyWith<$Res> {
  __$RequestActionStateCopyWithImpl(this._self, this._then);

  final _RequestActionState _self;
  final $Res Function(_RequestActionState) _then;

/// Create a copy of RequestActionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? running = freezed,Object? requestChanged = null,}) {
  return _then(_RequestActionState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,running: freezed == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as RequestActionKind?,requestChanged: null == requestChanged ? _self.requestChanged : requestChanged // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of RequestActionState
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
