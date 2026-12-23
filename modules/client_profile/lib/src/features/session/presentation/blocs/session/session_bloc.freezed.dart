// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionEvent()';
}


}





/// @nodoc


class SessionEnded implements SessionEvent {
  const SessionEnded({required this.reason, required this.userId, required this.canShow, this.guestKnown = false});
  

 final  SessionEndReason reason;
 final  String? userId;
 final  bool canShow;
@JsonKey() final  bool guestKnown;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionEnded&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.canShow, canShow) || other.canShow == canShow)&&(identical(other.guestKnown, guestKnown) || other.guestKnown == guestKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,userId,canShow,guestKnown);
}

@override
String toString() {
    return 'SessionEvent.ended(reason: $reason, userId: $userId, canShow: $canShow, guestKnown: $guestKnown)';
}


}




/// @nodoc


class SessionPromptAnswered implements SessionEvent {
  const SessionPromptAnswered({required this.signIn});
  

 final  bool signIn;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionPromptAnswered&&(identical(other.signIn, signIn) || other.signIn == signIn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,signIn);
}

@override
String toString() {
    return 'SessionEvent.promptAnswered(signIn: $signIn)';
}


}




/// @nodoc


class SessionNoticeAcknowledged implements SessionEvent {
  const SessionNoticeAcknowledged();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionNoticeAcknowledged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionEvent.noticeAcknowledged()';
}


}




/// @nodoc


class SessionFlowClosed implements SessionEvent {
  const SessionFlowClosed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionFlowClosed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionEvent.flowClosed()';
}


}




/// @nodoc


class SessionFlowSeen implements SessionEvent {
  const SessionFlowSeen();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionFlowSeen);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionEvent.flowSeen()';
}


}




/// @nodoc


class SessionSignInPushEnded implements SessionEvent {
  const SessionSignInPushEnded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionSignInPushEnded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionEvent.signInPushEnded()';
}


}




/// @nodoc


class SessionSignedIn implements SessionEvent {
  const SessionSignedIn();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionSignedIn);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionEvent.signedIn()';
}


}




/// @nodoc


class SessionUserChanged implements SessionEvent {
  const SessionUserChanged({required this.userId, required this.load});
  

 final  String? userId;
 final  SessionUserLoad load;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionUserChanged&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.load, load) || other.load == load));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,load);
}

@override
String toString() {
    return 'SessionEvent.userChanged(userId: $userId, load: $load)';
}


}




/// @nodoc


class SessionUserReloaded implements SessionEvent {
  const SessionUserReloaded({required this.userId, required this.load});
  

 final  String? userId;
 final  SessionUserLoad load;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionUserReloaded&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.load, load) || other.load == load));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,load);
}

@override
String toString() {
    return 'SessionEvent.userReloaded(userId: $userId, load: $load)';
}


}




/// @nodoc


class SessionAccountStateReported implements SessionEvent {
  const SessionAccountStateReported({required this.report, required this.userShown, required this.userLoading, this.shownRestriction});
  

 final  AccountStateReport report;
 final  bool userShown;
 final  bool userLoading;
 final  AccountRestriction? shownRestriction;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionAccountStateReported&&(identical(other.report, report) || other.report == report)&&(identical(other.userShown, userShown) || other.userShown == userShown)&&(identical(other.userLoading, userLoading) || other.userLoading == userLoading)&&(identical(other.shownRestriction, shownRestriction) || other.shownRestriction == shownRestriction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,report,userShown,userLoading,shownRestriction);
}

@override
String toString() {
    return 'SessionEvent.accountStateReported(report: $report, userShown: $userShown, userLoading: $userLoading, shownRestriction: $shownRestriction)';
}


}




/// @nodoc


class SessionDeletionRequested implements SessionEvent {
  const SessionDeletionRequested({required this.dueOn});
  

 final  DateTime dueOn;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionDeletionRequested&&(identical(other.dueOn, dueOn) || other.dueOn == dueOn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dueOn);
}

@override
String toString() {
    return 'SessionEvent.deletionRequested(dueOn: $dueOn)';
}


}




/// @nodoc
mixin _$SessionState {

 SessionPhase get phase; int get userReloads;
/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionStateCopyWith<SessionState> get copyWith => _$SessionStateCopyWithImpl<SessionState>(this as SessionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SessionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.userReloads, _this.userReloads) || other.userReloads == _this.userReloads));
}


@override
int get hashCode {
  final _this = this as SessionState;
  return Object.hash(runtimeType,_this.phase,_this.userReloads);
}

@override
String toString() {
  final _this = this as SessionState;
  return 'SessionState(phase: ${_this.phase}, userReloads: ${_this.userReloads})';
}


}

/// @nodoc
abstract mixin class $SessionStateCopyWith<$Res>  {
  factory $SessionStateCopyWith(SessionState value, $Res Function(SessionState) _then) = _$SessionStateCopyWithImpl;
@useResult
$Res call({
 SessionPhase phase, int userReloads
});




}
/// @nodoc
class _$SessionStateCopyWithImpl<$Res>
    implements $SessionStateCopyWith<$Res> {
  _$SessionStateCopyWithImpl(this._self, this._then);

  final SessionState _self;
  final $Res Function(SessionState) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? userReloads = null,}) {
  return _then(SessionState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SessionPhase,userReloads: null == userReloads ? _self.userReloads : userReloads // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _SessionState implements SessionState {
  const _SessionState({this.phase = const SessionActive(), this.userReloads = 0});
  

@override@JsonKey() final  SessionPhase phase;
@override@JsonKey() final  int userReloads;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionStateCopyWith<_SessionState> get copyWith => __$SessionStateCopyWithImpl<_SessionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.userReloads, userReloads) || other.userReloads == userReloads));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,userReloads);
}

@override
String toString() {
    return 'SessionState(phase: $phase, userReloads: $userReloads)';
}


}

/// @nodoc
abstract mixin class _$SessionStateCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory _$SessionStateCopyWith(_SessionState value, $Res Function(_SessionState) _then) = __$SessionStateCopyWithImpl;
@override @useResult
$Res call({
 SessionPhase phase, int userReloads
});




}
/// @nodoc
class __$SessionStateCopyWithImpl<$Res>
    implements _$SessionStateCopyWith<$Res> {
  __$SessionStateCopyWithImpl(this._self, this._then);

  final _SessionState _self;
  final $Res Function(_SessionState) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? userReloads = null,}) {
  return _then(_SessionState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SessionPhase,userReloads: null == userReloads ? _self.userReloads : userReloads // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
