// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_badge_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationBadgeEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationBadgeEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationBadgeEvent()';
}


}

/// @nodoc
class $NotificationBadgeEventCopyWith<$Res>  {
$NotificationBadgeEventCopyWith(NotificationBadgeEvent _, $Res Function(NotificationBadgeEvent) __);
}



/// @nodoc


class _RefreshRequested implements NotificationBadgeEvent {
  const _RefreshRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RefreshRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationBadgeEvent.refreshRequested()';
}


}




/// @nodoc


class _CountRead implements NotificationBadgeEvent {
  const _CountRead(this.unread);
  

 final  int unread;

/// Create a copy of NotificationBadgeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CountReadCopyWith<_CountRead> get copyWith => __$CountReadCopyWithImpl<_CountRead>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CountRead&&(identical(other.unread, unread) || other.unread == unread));
}


@override
int get hashCode {
    return Object.hash(runtimeType,unread);
}

@override
String toString() {
    return 'NotificationBadgeEvent.countRead(unread: $unread)';
}


}

/// @nodoc
abstract mixin class _$CountReadCopyWith<$Res> implements $NotificationBadgeEventCopyWith<$Res> {
  factory _$CountReadCopyWith(_CountRead value, $Res Function(_CountRead) _then) = __$CountReadCopyWithImpl;
@useResult
$Res call({
 int unread
});




}
/// @nodoc
class __$CountReadCopyWithImpl<$Res>
    implements _$CountReadCopyWith<$Res> {
  __$CountReadCopyWithImpl(this._self, this._then);

  final _CountRead _self;
  final $Res Function(_CountRead) _then;

/// Create a copy of NotificationBadgeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? unread = null,}) {
  return _then(_CountRead(
null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Cleared implements NotificationBadgeEvent {
  const _Cleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Cleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationBadgeEvent.cleared()';
}


}




/// @nodoc
mixin _$NotificationBadgeState {

/// The exact count; the badge widget shows "99+" above 99.
 int get unread;
/// Create a copy of NotificationBadgeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationBadgeStateCopyWith<NotificationBadgeState> get copyWith => _$NotificationBadgeStateCopyWithImpl<NotificationBadgeState>(this as NotificationBadgeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotificationBadgeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationBadgeState&&(identical(other.unread, _this.unread) || other.unread == _this.unread));
}


@override
int get hashCode {
  final _this = this as NotificationBadgeState;
  return Object.hash(runtimeType,_this.unread);
}

@override
String toString() {
  final _this = this as NotificationBadgeState;
  return 'NotificationBadgeState(unread: ${_this.unread})';
}


}

/// @nodoc
abstract mixin class $NotificationBadgeStateCopyWith<$Res>  {
  factory $NotificationBadgeStateCopyWith(NotificationBadgeState value, $Res Function(NotificationBadgeState) _then) = _$NotificationBadgeStateCopyWithImpl;
@useResult
$Res call({
 int unread
});




}
/// @nodoc
class _$NotificationBadgeStateCopyWithImpl<$Res>
    implements $NotificationBadgeStateCopyWith<$Res> {
  _$NotificationBadgeStateCopyWithImpl(this._self, this._then);

  final NotificationBadgeState _self;
  final $Res Function(NotificationBadgeState) _then;

/// Create a copy of NotificationBadgeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unread = null,}) {
  return _then(NotificationBadgeState(
unread: null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _NotificationBadgeState implements NotificationBadgeState {
  const _NotificationBadgeState({this.unread = 0});
  

/// The exact count; the badge widget shows "99+" above 99.
@override@JsonKey() final  int unread;

/// Create a copy of NotificationBadgeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationBadgeStateCopyWith<_NotificationBadgeState> get copyWith => __$NotificationBadgeStateCopyWithImpl<_NotificationBadgeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationBadgeState&&(identical(other.unread, unread) || other.unread == unread));
}


@override
int get hashCode {
    return Object.hash(runtimeType,unread);
}

@override
String toString() {
    return 'NotificationBadgeState(unread: $unread)';
}


}

/// @nodoc
abstract mixin class _$NotificationBadgeStateCopyWith<$Res> implements $NotificationBadgeStateCopyWith<$Res> {
  factory _$NotificationBadgeStateCopyWith(_NotificationBadgeState value, $Res Function(_NotificationBadgeState) _then) = __$NotificationBadgeStateCopyWithImpl;
@override @useResult
$Res call({
 int unread
});




}
/// @nodoc
class __$NotificationBadgeStateCopyWithImpl<$Res>
    implements _$NotificationBadgeStateCopyWith<$Res> {
  __$NotificationBadgeStateCopyWithImpl(this._self, this._then);

  final _NotificationBadgeState _self;
  final $Res Function(_NotificationBadgeState) _then;

/// Create a copy of NotificationBadgeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unread = null,}) {
  return _then(_NotificationBadgeState(
unread: null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
