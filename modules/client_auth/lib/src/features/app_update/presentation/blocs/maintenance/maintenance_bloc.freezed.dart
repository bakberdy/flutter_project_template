// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'maintenance_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MaintenanceEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MaintenanceEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MaintenanceEvent()';
}


}

/// @nodoc
class $MaintenanceEventCopyWith<$Res>  {
$MaintenanceEventCopyWith(MaintenanceEvent _, $Res Function(MaintenanceEvent) __);
}



/// @nodoc


class _Started implements MaintenanceEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MaintenanceEvent.started()';
}


}




/// @nodoc


class _Resumed implements MaintenanceEvent {
  const _Resumed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Resumed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MaintenanceEvent.resumed()';
}


}




/// @nodoc


class _Dismissed implements MaintenanceEvent {
  const _Dismissed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Dismissed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MaintenanceEvent.dismissed()';
}


}




/// @nodoc


class _ServiceUnavailable implements MaintenanceEvent {
  const _ServiceUnavailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MaintenanceEvent.serviceUnavailable()';
}


}




/// @nodoc


class _RetryRequested implements MaintenanceEvent {
  const _RetryRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RetryRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MaintenanceEvent.retryRequested()';
}


}




/// @nodoc
mixin _$MaintenanceState {

 MaintenanceNotice get notice;/// The blocking "under maintenance" state shows; [window] gives the end.
 bool get blocking;/// The window last known, for the text of the blocking state.
 MaintenanceWindow? get window;/// "Try again" is running.
 bool get retrying;
/// Create a copy of MaintenanceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MaintenanceStateCopyWith<MaintenanceState> get copyWith => _$MaintenanceStateCopyWithImpl<MaintenanceState>(this as MaintenanceState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MaintenanceState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MaintenanceState&&(identical(other.notice, _this.notice) || other.notice == _this.notice)&&(identical(other.blocking, _this.blocking) || other.blocking == _this.blocking)&&(identical(other.window, _this.window) || other.window == _this.window)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying));
}


@override
int get hashCode {
  final _this = this as MaintenanceState;
  return Object.hash(runtimeType,_this.notice,_this.blocking,_this.window,_this.retrying);
}

@override
String toString() {
  final _this = this as MaintenanceState;
  return 'MaintenanceState(notice: ${_this.notice}, blocking: ${_this.blocking}, window: ${_this.window}, retrying: ${_this.retrying})';
}


}

/// @nodoc
abstract mixin class $MaintenanceStateCopyWith<$Res>  {
  factory $MaintenanceStateCopyWith(MaintenanceState value, $Res Function(MaintenanceState) _then) = _$MaintenanceStateCopyWithImpl;
@useResult
$Res call({
 MaintenanceNotice notice, bool blocking, MaintenanceWindow? window, bool retrying
});


$MaintenanceNoticeCopyWith<$Res> get notice;

}
/// @nodoc
class _$MaintenanceStateCopyWithImpl<$Res>
    implements $MaintenanceStateCopyWith<$Res> {
  _$MaintenanceStateCopyWithImpl(this._self, this._then);

  final MaintenanceState _self;
  final $Res Function(MaintenanceState) _then;

/// Create a copy of MaintenanceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notice = null,Object? blocking = null,Object? window = freezed,Object? retrying = null,}) {
  return _then(MaintenanceState(
notice: null == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as MaintenanceNotice,blocking: null == blocking ? _self.blocking : blocking // ignore: cast_nullable_to_non_nullable
as bool,window: freezed == window ? _self.window : window // ignore: cast_nullable_to_non_nullable
as MaintenanceWindow?,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of MaintenanceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MaintenanceNoticeCopyWith<$Res> get notice {
  
  return $MaintenanceNoticeCopyWith<$Res>(_self.notice, (value) {
    return _then(_self.copyWith(notice: value));
  });
}
}



/// @nodoc


class _MaintenanceState implements MaintenanceState {
  const _MaintenanceState({this.notice = const MaintenanceNotice.none(), this.blocking = false, this.window, this.retrying = false});
  

@override@JsonKey() final  MaintenanceNotice notice;
/// The blocking "under maintenance" state shows; [window] gives the end.
@override@JsonKey() final  bool blocking;
/// The window last known, for the text of the blocking state.
@override final  MaintenanceWindow? window;
/// "Try again" is running.
@override@JsonKey() final  bool retrying;

/// Create a copy of MaintenanceState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MaintenanceStateCopyWith<_MaintenanceState> get copyWith => __$MaintenanceStateCopyWithImpl<_MaintenanceState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MaintenanceState&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.blocking, blocking) || other.blocking == blocking)&&(identical(other.window, window) || other.window == window)&&(identical(other.retrying, retrying) || other.retrying == retrying));
}


@override
int get hashCode {
    return Object.hash(runtimeType,notice,blocking,window,retrying);
}

@override
String toString() {
    return 'MaintenanceState(notice: $notice, blocking: $blocking, window: $window, retrying: $retrying)';
}


}

/// @nodoc
abstract mixin class _$MaintenanceStateCopyWith<$Res> implements $MaintenanceStateCopyWith<$Res> {
  factory _$MaintenanceStateCopyWith(_MaintenanceState value, $Res Function(_MaintenanceState) _then) = __$MaintenanceStateCopyWithImpl;
@override @useResult
$Res call({
 MaintenanceNotice notice, bool blocking, MaintenanceWindow? window, bool retrying
});


@override $MaintenanceNoticeCopyWith<$Res> get notice;

}
/// @nodoc
class __$MaintenanceStateCopyWithImpl<$Res>
    implements _$MaintenanceStateCopyWith<$Res> {
  __$MaintenanceStateCopyWithImpl(this._self, this._then);

  final _MaintenanceState _self;
  final $Res Function(_MaintenanceState) _then;

/// Create a copy of MaintenanceState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notice = null,Object? blocking = null,Object? window = freezed,Object? retrying = null,}) {
  return _then(_MaintenanceState(
notice: null == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as MaintenanceNotice,blocking: null == blocking ? _self.blocking : blocking // ignore: cast_nullable_to_non_nullable
as bool,window: freezed == window ? _self.window : window // ignore: cast_nullable_to_non_nullable
as MaintenanceWindow?,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of MaintenanceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MaintenanceNoticeCopyWith<$Res> get notice {
  
  return $MaintenanceNoticeCopyWith<$Res>(_self.notice, (value) {
    return _then(_self.copyWith(notice: value));
  });
}
}

// dart format on
