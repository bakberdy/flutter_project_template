// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'guest_wall_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GuestWallEvent {

 PendingDestination get destination; SignInMode get mode;
/// Create a copy of GuestWallEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuestWallEventCopyWith<GuestWallEvent> get copyWith => _$GuestWallEventCopyWithImpl<GuestWallEvent>(this as GuestWallEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GuestWallEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestWallEvent&&(identical(other.destination, _this.destination) || other.destination == _this.destination)&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}


@override
int get hashCode {
  final _this = this as GuestWallEvent;
  return Object.hash(runtimeType,_this.destination,_this.mode);
}

@override
String toString() {
  final _this = this as GuestWallEvent;
  return 'GuestWallEvent(destination: ${_this.destination}, mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $GuestWallEventCopyWith<$Res>  {
  factory $GuestWallEventCopyWith(GuestWallEvent value, $Res Function(GuestWallEvent) _then) = _$GuestWallEventCopyWithImpl;
@useResult
$Res call({
 PendingDestination destination, SignInMode mode
});




}
/// @nodoc
class _$GuestWallEventCopyWithImpl<$Res>
    implements $GuestWallEventCopyWith<$Res> {
  _$GuestWallEventCopyWithImpl(this._self, this._then);

  final GuestWallEvent _self;
  final $Res Function(GuestWallEvent) _then;

/// Create a copy of GuestWallEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? destination = null,Object? mode = null,}) {
  return _then(GuestWallEvent.signInRequested(
destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as PendingDestination,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as SignInMode,
  ));
}

}



/// @nodoc


class _SignInRequested implements GuestWallEvent {
  const _SignInRequested({required this.destination, required this.mode});
  

@override final  PendingDestination destination;
@override final  SignInMode mode;

/// Create a copy of GuestWallEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignInRequestedCopyWith<_SignInRequested> get copyWith => __$SignInRequestedCopyWithImpl<_SignInRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignInRequested&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,destination,mode);
}

@override
String toString() {
    return 'GuestWallEvent.signInRequested(destination: $destination, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$SignInRequestedCopyWith<$Res> implements $GuestWallEventCopyWith<$Res> {
  factory _$SignInRequestedCopyWith(_SignInRequested value, $Res Function(_SignInRequested) _then) = __$SignInRequestedCopyWithImpl;
@override @useResult
$Res call({
 PendingDestination destination, SignInMode mode
});




}
/// @nodoc
class __$SignInRequestedCopyWithImpl<$Res>
    implements _$SignInRequestedCopyWith<$Res> {
  __$SignInRequestedCopyWithImpl(this._self, this._then);

  final _SignInRequested _self;
  final $Res Function(_SignInRequested) _then;

/// Create a copy of GuestWallEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? destination = null,Object? mode = null,}) {
  return _then(_SignInRequested(
destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as PendingDestination,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as SignInMode,
  ));
}


}

/// @nodoc
mixin _$GuestWallState {

 StateStatus get status;/// The mode of the sign-in flow the last request opens; null before the
/// first request.
 SignInMode? get mode;
/// Create a copy of GuestWallState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuestWallStateCopyWith<GuestWallState> get copyWith => _$GuestWallStateCopyWithImpl<GuestWallState>(this as GuestWallState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GuestWallState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestWallState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}


@override
int get hashCode {
  final _this = this as GuestWallState;
  return Object.hash(runtimeType,_this.status,_this.mode);
}

@override
String toString() {
  final _this = this as GuestWallState;
  return 'GuestWallState(status: ${_this.status}, mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $GuestWallStateCopyWith<$Res>  {
  factory $GuestWallStateCopyWith(GuestWallState value, $Res Function(GuestWallState) _then) = _$GuestWallStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, SignInMode? mode
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$GuestWallStateCopyWithImpl<$Res>
    implements $GuestWallStateCopyWith<$Res> {
  _$GuestWallStateCopyWithImpl(this._self, this._then);

  final GuestWallState _self;
  final $Res Function(GuestWallState) _then;

/// Create a copy of GuestWallState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? mode = freezed,}) {
  return _then(GuestWallState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as SignInMode?,
  ));
}
/// Create a copy of GuestWallState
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


class _GuestWallState implements GuestWallState {
  const _GuestWallState({this.status = const StateStatus.initial(), this.mode});
  

@override@JsonKey() final  StateStatus status;
/// The mode of the sign-in flow the last request opens; null before the
/// first request.
@override final  SignInMode? mode;

/// Create a copy of GuestWallState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuestWallStateCopyWith<_GuestWallState> get copyWith => __$GuestWallStateCopyWithImpl<_GuestWallState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuestWallState&&(identical(other.status, status) || other.status == status)&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,mode);
}

@override
String toString() {
    return 'GuestWallState(status: $status, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$GuestWallStateCopyWith<$Res> implements $GuestWallStateCopyWith<$Res> {
  factory _$GuestWallStateCopyWith(_GuestWallState value, $Res Function(_GuestWallState) _then) = __$GuestWallStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, SignInMode? mode
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$GuestWallStateCopyWithImpl<$Res>
    implements _$GuestWallStateCopyWith<$Res> {
  __$GuestWallStateCopyWithImpl(this._self, this._then);

  final _GuestWallState _self;
  final $Res Function(_GuestWallState) _then;

/// Create a copy of GuestWallState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? mode = freezed,}) {
  return _then(_GuestWallState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as SignInMode?,
  ));
}

/// Create a copy of GuestWallState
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
