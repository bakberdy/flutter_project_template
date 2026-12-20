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


class _Retried implements SessionsEvent {
  const _Retried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Retried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionsEvent.retried()';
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

 SessionList get sessions;/// The list's load. An error keeps its failure while Retry runs.
 StateStatus get listStatus;/// The failure of the last revoke, shown once.
 Failure? get transientActionFailure;/// This device's own session was revoked: the user is signed out.
 bool get signedOutThisDevice;/// Retry on the load error.
 ButtonStatus get retryButton;/// The revoke action of each row.
 ButtonStatus get revokeButton;/// "Sign out all other devices".
 ButtonStatus get revokeOthersButton;/// The confirm button of the confirmation sheet.
 ButtonStatus get confirmButton;
/// Create a copy of SessionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionsStateCopyWith<SessionsState> get copyWith => _$SessionsStateCopyWithImpl<SessionsState>(this as SessionsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SessionsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionsState&&(identical(other.sessions, _this.sessions) || other.sessions == _this.sessions)&&(identical(other.listStatus, _this.listStatus) || other.listStatus == _this.listStatus)&&(identical(other.transientActionFailure, _this.transientActionFailure) || other.transientActionFailure == _this.transientActionFailure)&&(identical(other.signedOutThisDevice, _this.signedOutThisDevice) || other.signedOutThisDevice == _this.signedOutThisDevice)&&(identical(other.retryButton, _this.retryButton) || other.retryButton == _this.retryButton)&&(identical(other.revokeButton, _this.revokeButton) || other.revokeButton == _this.revokeButton)&&(identical(other.revokeOthersButton, _this.revokeOthersButton) || other.revokeOthersButton == _this.revokeOthersButton)&&(identical(other.confirmButton, _this.confirmButton) || other.confirmButton == _this.confirmButton));
}


@override
int get hashCode {
  final _this = this as SessionsState;
  return Object.hash(runtimeType,_this.sessions,_this.listStatus,_this.transientActionFailure,_this.signedOutThisDevice,_this.retryButton,_this.revokeButton,_this.revokeOthersButton,_this.confirmButton);
}

@override
String toString() {
  final _this = this as SessionsState;
  return 'SessionsState(sessions: ${_this.sessions}, listStatus: ${_this.listStatus}, transientActionFailure: ${_this.transientActionFailure}, signedOutThisDevice: ${_this.signedOutThisDevice}, retryButton: ${_this.retryButton}, revokeButton: ${_this.revokeButton}, revokeOthersButton: ${_this.revokeOthersButton}, confirmButton: ${_this.confirmButton})';
}


}

/// @nodoc
abstract mixin class $SessionsStateCopyWith<$Res>  {
  factory $SessionsStateCopyWith(SessionsState value, $Res Function(SessionsState) _then) = _$SessionsStateCopyWithImpl;
@useResult
$Res call({
 SessionList sessions, StateStatus listStatus, Failure? transientActionFailure, bool signedOutThisDevice, ButtonStatus retryButton, ButtonStatus revokeButton, ButtonStatus revokeOthersButton, ButtonStatus confirmButton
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
@pragma('vm:prefer-inline') @override $Res call({Object? sessions = null,Object? listStatus = null,Object? transientActionFailure = freezed,Object? signedOutThisDevice = null,Object? retryButton = null,Object? revokeButton = null,Object? revokeOthersButton = null,Object? confirmButton = null,}) {
  return _then(SessionsState(
sessions: null == sessions ? _self.sessions : sessions // ignore: cast_nullable_to_non_nullable
as SessionList,listStatus: null == listStatus ? _self.listStatus : listStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,transientActionFailure: freezed == transientActionFailure ? _self.transientActionFailure : transientActionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,signedOutThisDevice: null == signedOutThisDevice ? _self.signedOutThisDevice : signedOutThisDevice // ignore: cast_nullable_to_non_nullable
as bool,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,revokeButton: null == revokeButton ? _self.revokeButton : revokeButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,revokeOthersButton: null == revokeOthersButton ? _self.revokeOthersButton : revokeOthersButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,confirmButton: null == confirmButton ? _self.confirmButton : confirmButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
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


class _SessionsState implements SessionsState {
  const _SessionsState({this.sessions = const SessionList(), this.listStatus = const StateStatus.initial(), this.transientActionFailure, this.signedOutThisDevice = false, this.retryButton = ButtonStatus.enabled, this.revokeButton = ButtonStatus.enabled, this.revokeOthersButton = ButtonStatus.disabled, this.confirmButton = ButtonStatus.enabled});
  

@override@JsonKey() final  SessionList sessions;
/// The list's load. An error keeps its failure while Retry runs.
@override@JsonKey() final  StateStatus listStatus;
/// The failure of the last revoke, shown once.
@override final  Failure? transientActionFailure;
/// This device's own session was revoked: the user is signed out.
@override@JsonKey() final  bool signedOutThisDevice;
/// Retry on the load error.
@override@JsonKey() final  ButtonStatus retryButton;
/// The revoke action of each row.
@override@JsonKey() final  ButtonStatus revokeButton;
/// "Sign out all other devices".
@override@JsonKey() final  ButtonStatus revokeOthersButton;
/// The confirm button of the confirmation sheet.
@override@JsonKey() final  ButtonStatus confirmButton;

/// Create a copy of SessionsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionsStateCopyWith<_SessionsState> get copyWith => __$SessionsStateCopyWithImpl<_SessionsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionsState&&(identical(other.sessions, sessions) || other.sessions == sessions)&&(identical(other.listStatus, listStatus) || other.listStatus == listStatus)&&(identical(other.transientActionFailure, transientActionFailure) || other.transientActionFailure == transientActionFailure)&&(identical(other.signedOutThisDevice, signedOutThisDevice) || other.signedOutThisDevice == signedOutThisDevice)&&(identical(other.retryButton, retryButton) || other.retryButton == retryButton)&&(identical(other.revokeButton, revokeButton) || other.revokeButton == revokeButton)&&(identical(other.revokeOthersButton, revokeOthersButton) || other.revokeOthersButton == revokeOthersButton)&&(identical(other.confirmButton, confirmButton) || other.confirmButton == confirmButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sessions,listStatus,transientActionFailure,signedOutThisDevice,retryButton,revokeButton,revokeOthersButton,confirmButton);
}

@override
String toString() {
    return 'SessionsState(sessions: $sessions, listStatus: $listStatus, transientActionFailure: $transientActionFailure, signedOutThisDevice: $signedOutThisDevice, retryButton: $retryButton, revokeButton: $revokeButton, revokeOthersButton: $revokeOthersButton, confirmButton: $confirmButton)';
}


}

/// @nodoc
abstract mixin class _$SessionsStateCopyWith<$Res> implements $SessionsStateCopyWith<$Res> {
  factory _$SessionsStateCopyWith(_SessionsState value, $Res Function(_SessionsState) _then) = __$SessionsStateCopyWithImpl;
@override @useResult
$Res call({
 SessionList sessions, StateStatus listStatus, Failure? transientActionFailure, bool signedOutThisDevice, ButtonStatus retryButton, ButtonStatus revokeButton, ButtonStatus revokeOthersButton, ButtonStatus confirmButton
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
@override @pragma('vm:prefer-inline') $Res call({Object? sessions = null,Object? listStatus = null,Object? transientActionFailure = freezed,Object? signedOutThisDevice = null,Object? retryButton = null,Object? revokeButton = null,Object? revokeOthersButton = null,Object? confirmButton = null,}) {
  return _then(_SessionsState(
sessions: null == sessions ? _self.sessions : sessions // ignore: cast_nullable_to_non_nullable
as SessionList,listStatus: null == listStatus ? _self.listStatus : listStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,transientActionFailure: freezed == transientActionFailure ? _self.transientActionFailure : transientActionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,signedOutThisDevice: null == signedOutThisDevice ? _self.signedOutThisDevice : signedOutThisDevice // ignore: cast_nullable_to_non_nullable
as bool,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,revokeButton: null == revokeButton ? _self.revokeButton : revokeButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,revokeOthersButton: null == revokeOthersButton ? _self.revokeOthersButton : revokeOthersButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,confirmButton: null == confirmButton ? _self.confirmButton : confirmButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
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
