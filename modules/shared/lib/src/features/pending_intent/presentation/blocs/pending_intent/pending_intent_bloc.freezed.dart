// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_intent_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PendingIntentEvent {

 User get user; Set<String> get actionTypes;
/// Create a copy of PendingIntentEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingIntentEventCopyWith<PendingIntentEvent> get copyWith => _$PendingIntentEventCopyWithImpl<PendingIntentEvent>(this as PendingIntentEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingIntentEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingIntentEvent&&(identical(other.user, _this.user) || other.user == _this.user)&&const DeepCollectionEquality().equals(other.actionTypes, _this.actionTypes));
}


@override
int get hashCode {
  final _this = this as PendingIntentEvent;
  return Object.hash(runtimeType,_this.user,const DeepCollectionEquality().hash(_this.actionTypes));
}

@override
String toString() {
  final _this = this as PendingIntentEvent;
  return 'PendingIntentEvent(user: ${_this.user}, actionTypes: ${_this.actionTypes})';
}


}

/// @nodoc
abstract mixin class $PendingIntentEventCopyWith<$Res>  {
  factory $PendingIntentEventCopyWith(PendingIntentEvent value, $Res Function(PendingIntentEvent) _then) = _$PendingIntentEventCopyWithImpl;
@useResult
$Res call({
 User user, Set<String> actionTypes
});




}
/// @nodoc
class _$PendingIntentEventCopyWithImpl<$Res>
    implements $PendingIntentEventCopyWith<$Res> {
  _$PendingIntentEventCopyWithImpl(this._self, this._then);

  final PendingIntentEvent _self;
  final $Res Function(PendingIntentEvent) _then;

/// Create a copy of PendingIntentEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? actionTypes = null,}) {
  return _then(PendingIntentEvent.resumeRequested(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,actionTypes: null == actionTypes ? _self.actionTypes : actionTypes // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}



/// @nodoc


class _ResumeRequested implements PendingIntentEvent {
  const _ResumeRequested({required this.user, required  Set<String> actionTypes}): _actionTypes = actionTypes;
  

@override final  User user;
 final  Set<String> _actionTypes;
@override Set<String> get actionTypes {
  if (_actionTypes is EqualUnmodifiableSetView) return _actionTypes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_actionTypes);
}


/// Create a copy of PendingIntentEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResumeRequestedCopyWith<_ResumeRequested> get copyWith => __$ResumeRequestedCopyWithImpl<_ResumeRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResumeRequested&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other.actionTypes, _actionTypes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user,const DeepCollectionEquality().hash(_actionTypes));
}

@override
String toString() {
    return 'PendingIntentEvent.resumeRequested(user: $user, actionTypes: $actionTypes)';
}


}

/// @nodoc
abstract mixin class _$ResumeRequestedCopyWith<$Res> implements $PendingIntentEventCopyWith<$Res> {
  factory _$ResumeRequestedCopyWith(_ResumeRequested value, $Res Function(_ResumeRequested) _then) = __$ResumeRequestedCopyWithImpl;
@override @useResult
$Res call({
 User user, Set<String> actionTypes
});




}
/// @nodoc
class __$ResumeRequestedCopyWithImpl<$Res>
    implements _$ResumeRequestedCopyWith<$Res> {
  __$ResumeRequestedCopyWithImpl(this._self, this._then);

  final _ResumeRequested _self;
  final $Res Function(_ResumeRequested) _then;

/// Create a copy of PendingIntentEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? actionTypes = null,}) {
  return _then(_ResumeRequested(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,actionTypes: null == actionTypes ? _self._actionTypes : actionTypes // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

/// @nodoc
mixin _$PendingIntentState {

 StateStatus get status;/// What the last resume found; null before the first one finishes.
 PendingResolution? get resolution;
/// Create a copy of PendingIntentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingIntentStateCopyWith<PendingIntentState> get copyWith => _$PendingIntentStateCopyWithImpl<PendingIntentState>(this as PendingIntentState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingIntentState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingIntentState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.resolution, _this.resolution) || other.resolution == _this.resolution));
}


@override
int get hashCode {
  final _this = this as PendingIntentState;
  return Object.hash(runtimeType,_this.status,_this.resolution);
}

@override
String toString() {
  final _this = this as PendingIntentState;
  return 'PendingIntentState(status: ${_this.status}, resolution: ${_this.resolution})';
}


}

/// @nodoc
abstract mixin class $PendingIntentStateCopyWith<$Res>  {
  factory $PendingIntentStateCopyWith(PendingIntentState value, $Res Function(PendingIntentState) _then) = _$PendingIntentStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, PendingResolution? resolution
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$PendingIntentStateCopyWithImpl<$Res>
    implements $PendingIntentStateCopyWith<$Res> {
  _$PendingIntentStateCopyWithImpl(this._self, this._then);

  final PendingIntentState _self;
  final $Res Function(PendingIntentState) _then;

/// Create a copy of PendingIntentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? resolution = freezed,}) {
  return _then(PendingIntentState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,resolution: freezed == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as PendingResolution?,
  ));
}
/// Create a copy of PendingIntentState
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


class _PendingIntentState implements PendingIntentState {
  const _PendingIntentState({this.status = const StateStatus.initial(), this.resolution});
  

@override@JsonKey() final  StateStatus status;
/// What the last resume found; null before the first one finishes.
@override final  PendingResolution? resolution;

/// Create a copy of PendingIntentState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingIntentStateCopyWith<_PendingIntentState> get copyWith => __$PendingIntentStateCopyWithImpl<_PendingIntentState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingIntentState&&(identical(other.status, status) || other.status == status)&&(identical(other.resolution, resolution) || other.resolution == resolution));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,resolution);
}

@override
String toString() {
    return 'PendingIntentState(status: $status, resolution: $resolution)';
}


}

/// @nodoc
abstract mixin class _$PendingIntentStateCopyWith<$Res> implements $PendingIntentStateCopyWith<$Res> {
  factory _$PendingIntentStateCopyWith(_PendingIntentState value, $Res Function(_PendingIntentState) _then) = __$PendingIntentStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, PendingResolution? resolution
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$PendingIntentStateCopyWithImpl<$Res>
    implements _$PendingIntentStateCopyWith<$Res> {
  __$PendingIntentStateCopyWithImpl(this._self, this._then);

  final _PendingIntentState _self;
  final $Res Function(_PendingIntentState) _then;

/// Create a copy of PendingIntentState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? resolution = freezed,}) {
  return _then(_PendingIntentState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,resolution: freezed == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as PendingResolution?,
  ));
}

/// Create a copy of PendingIntentState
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
