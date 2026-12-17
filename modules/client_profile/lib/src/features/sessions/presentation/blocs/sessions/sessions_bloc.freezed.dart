// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sessions_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionsEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionsEvent()';
}


}

/// @nodoc
class $SessionsEventCopyWith<$Res>  {
$SessionsEventCopyWith(SessionsEvent _, $Res Function(SessionsEvent) __);
}



/// @nodoc


class _Started implements SessionsEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionsEvent.started()';
}


}




/// @nodoc


class _Refreshed implements SessionsEvent {
  const _Refreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Refreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionsEvent.refreshed()';
}


}




/// @nodoc


class _SessionRevokeRequested implements SessionsEvent {
  const _SessionRevokeRequested(this.sessionId);
  

 final  String sessionId;

/// Create a copy of SessionsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionRevokeRequestedCopyWith<_SessionRevokeRequested> get copyWith => __$SessionRevokeRequestedCopyWithImpl<_SessionRevokeRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionRevokeRequested&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sessionId);
}

@override
String toString() {
    return 'SessionsEvent.sessionRevokeRequested(sessionId: $sessionId)';
}


}

/// @nodoc
abstract mixin class _$SessionRevokeRequestedCopyWith<$Res> implements $SessionsEventCopyWith<$Res> {
  factory _$SessionRevokeRequestedCopyWith(_SessionRevokeRequested value, $Res Function(_SessionRevokeRequested) _then) = __$SessionRevokeRequestedCopyWithImpl;
@useResult
$Res call({
 String sessionId
});




}
/// @nodoc
class __$SessionRevokeRequestedCopyWithImpl<$Res>
    implements _$SessionRevokeRequestedCopyWith<$Res> {
  __$SessionRevokeRequestedCopyWithImpl(this._self, this._then);

  final _SessionRevokeRequested _self;
  final $Res Function(_SessionRevokeRequested) _then;

/// Create a copy of SessionsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sessionId = null,}) {
  return _then(_SessionRevokeRequested(
null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _RevokeOthersRequested implements SessionsEvent {
  const _RevokeOthersRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RevokeOthersRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionsEvent.revokeOthersRequested()';
}


}




/// @nodoc


class _TransientFailureAcknowledged implements SessionsEvent {
  const _TransientFailureAcknowledged();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransientFailureAcknowledged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionsEvent.transientFailureAcknowledged()';
}


}




/// @nodoc
mixin _$SessionsState {

 List<DeviceSession> get sessions; StateStatus get listStatus;/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
 Failure? get listFailure;/// The failure of the last revoke, shown once.
 Failure? get transientActionFailure; String? get revokingSessionId; bool get revokingOthers;/// This device's own session was revoked: the user is signed out
/// (Story 101.5).
 bool get signedOutThisDevice;
/// Create a copy of SessionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionsStateCopyWith<SessionsState> get copyWith => _$SessionsStateCopyWithImpl<SessionsState>(this as SessionsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SessionsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionsState&&const DeepCollectionEquality().equals(other.sessions, _this.sessions)&&(identical(other.listStatus, _this.listStatus) || other.listStatus == _this.listStatus)&&(identical(other.listFailure, _this.listFailure) || other.listFailure == _this.listFailure)&&(identical(other.transientActionFailure, _this.transientActionFailure) || other.transientActionFailure == _this.transientActionFailure)&&(identical(other.revokingSessionId, _this.revokingSessionId) || other.revokingSessionId == _this.revokingSessionId)&&(identical(other.revokingOthers, _this.revokingOthers) || other.revokingOthers == _this.revokingOthers)&&(identical(other.signedOutThisDevice, _this.signedOutThisDevice) || other.signedOutThisDevice == _this.signedOutThisDevice));
}


@override
int get hashCode {
  final _this = this as SessionsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.sessions),_this.listStatus,_this.listFailure,_this.transientActionFailure,_this.revokingSessionId,_this.revokingOthers,_this.signedOutThisDevice);
}

@override
String toString() {
  final _this = this as SessionsState;
  return 'SessionsState(sessions: ${_this.sessions}, listStatus: ${_this.listStatus}, listFailure: ${_this.listFailure}, transientActionFailure: ${_this.transientActionFailure}, revokingSessionId: ${_this.revokingSessionId}, revokingOthers: ${_this.revokingOthers}, signedOutThisDevice: ${_this.signedOutThisDevice})';
}


}

/// @nodoc
abstract mixin class $SessionsStateCopyWith<$Res>  {
  factory $SessionsStateCopyWith(SessionsState value, $Res Function(SessionsState) _then) = _$SessionsStateCopyWithImpl;
@useResult
$Res call({
 List<DeviceSession> sessions, StateStatus listStatus, Failure? listFailure, Failure? transientActionFailure, String? revokingSessionId, bool revokingOthers, bool signedOutThisDevice
});


$StateStatusCopyWith<$Res> get listStatus;

}
/// @nodoc
class _$SessionsStateCopyWithImpl<$Res>
    implements $SessionsStateCopyWith<$Res> {
  _$SessionsStateCopyWithImpl(this._self, this._then);

  final SessionsState _self;
  final $Res Function(SessionsState) _then;

/// Create a copy of SessionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessions = null,Object? listStatus = null,Object? listFailure = freezed,Object? transientActionFailure = freezed,Object? revokingSessionId = freezed,Object? revokingOthers = null,Object? signedOutThisDevice = null,}) {
  return _then(SessionsState(
sessions: null == sessions ? _self.sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<DeviceSession>,listStatus: null == listStatus ? _self.listStatus : listStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,listFailure: freezed == listFailure ? _self.listFailure : listFailure // ignore: cast_nullable_to_non_nullable
as Failure?,transientActionFailure: freezed == transientActionFailure ? _self.transientActionFailure : transientActionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,revokingSessionId: freezed == revokingSessionId ? _self.revokingSessionId : revokingSessionId // ignore: cast_nullable_to_non_nullable
as String?,revokingOthers: null == revokingOthers ? _self.revokingOthers : revokingOthers // ignore: cast_nullable_to_non_nullable
as bool,signedOutThisDevice: null == signedOutThisDevice ? _self.signedOutThisDevice : signedOutThisDevice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SessionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get listStatus {
  
  return $StateStatusCopyWith<$Res>(_self.listStatus, (value) {
    return _then(_self.copyWith(listStatus: value));
  });
}
}



/// @nodoc


class _SessionsState extends SessionsState {
  const _SessionsState({ List<DeviceSession> sessions = const <DeviceSession>[], this.listStatus = const StateStatus.initial(), this.listFailure, this.transientActionFailure, this.revokingSessionId, this.revokingOthers = false, this.signedOutThisDevice = false}): _sessions = sessions,super._();
  

 final  List<DeviceSession> _sessions;
@override@JsonKey() List<DeviceSession> get sessions {
  if (_sessions is EqualUnmodifiableListView) return _sessions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sessions);
}

@override@JsonKey() final  StateStatus listStatus;
/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
@override final  Failure? listFailure;
/// The failure of the last revoke, shown once.
@override final  Failure? transientActionFailure;
@override final  String? revokingSessionId;
@override@JsonKey() final  bool revokingOthers;
/// This device's own session was revoked: the user is signed out
/// (Story 101.5).
@override@JsonKey() final  bool signedOutThisDevice;

/// Create a copy of SessionsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionsStateCopyWith<_SessionsState> get copyWith => __$SessionsStateCopyWithImpl<_SessionsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionsState&&const DeepCollectionEquality().equals(other.sessions, _sessions)&&(identical(other.listStatus, listStatus) || other.listStatus == listStatus)&&(identical(other.listFailure, listFailure) || other.listFailure == listFailure)&&(identical(other.transientActionFailure, transientActionFailure) || other.transientActionFailure == transientActionFailure)&&(identical(other.revokingSessionId, revokingSessionId) || other.revokingSessionId == revokingSessionId)&&(identical(other.revokingOthers, revokingOthers) || other.revokingOthers == revokingOthers)&&(identical(other.signedOutThisDevice, signedOutThisDevice) || other.signedOutThisDevice == signedOutThisDevice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_sessions),listStatus,listFailure,transientActionFailure,revokingSessionId,revokingOthers,signedOutThisDevice);
}

@override
String toString() {
    return 'SessionsState(sessions: $sessions, listStatus: $listStatus, listFailure: $listFailure, transientActionFailure: $transientActionFailure, revokingSessionId: $revokingSessionId, revokingOthers: $revokingOthers, signedOutThisDevice: $signedOutThisDevice)';
}


}

/// @nodoc
abstract mixin class _$SessionsStateCopyWith<$Res> implements $SessionsStateCopyWith<$Res> {
  factory _$SessionsStateCopyWith(_SessionsState value, $Res Function(_SessionsState) _then) = __$SessionsStateCopyWithImpl;
@override @useResult
$Res call({
 List<DeviceSession> sessions, StateStatus listStatus, Failure? listFailure, Failure? transientActionFailure, String? revokingSessionId, bool revokingOthers, bool signedOutThisDevice
});


@override $StateStatusCopyWith<$Res> get listStatus;

}
/// @nodoc
class __$SessionsStateCopyWithImpl<$Res>
    implements _$SessionsStateCopyWith<$Res> {
  __$SessionsStateCopyWithImpl(this._self, this._then);

  final _SessionsState _self;
  final $Res Function(_SessionsState) _then;

/// Create a copy of SessionsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessions = null,Object? listStatus = null,Object? listFailure = freezed,Object? transientActionFailure = freezed,Object? revokingSessionId = freezed,Object? revokingOthers = null,Object? signedOutThisDevice = null,}) {
  return _then(_SessionsState(
sessions: null == sessions ? _self._sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<DeviceSession>,listStatus: null == listStatus ? _self.listStatus : listStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,listFailure: freezed == listFailure ? _self.listFailure : listFailure // ignore: cast_nullable_to_non_nullable
as Failure?,transientActionFailure: freezed == transientActionFailure ? _self.transientActionFailure : transientActionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,revokingSessionId: freezed == revokingSessionId ? _self.revokingSessionId : revokingSessionId // ignore: cast_nullable_to_non_nullable
as String?,revokingOthers: null == revokingOthers ? _self.revokingOthers : revokingOthers // ignore: cast_nullable_to_non_nullable
as bool,signedOutThisDevice: null == signedOutThisDevice ? _self.signedOutThisDevice : signedOutThisDevice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SessionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get listStatus {
  
  return $StateStatusCopyWith<$Res>(_self.listStatus, (value) {
    return _then(_self.copyWith(listStatus: value));
  });
}
}

// dart format on
