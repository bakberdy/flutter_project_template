// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'countdown_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CountdownEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CountdownEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CountdownEvent()';
}


}





/// @nodoc


class CountdownStarted implements CountdownEvent {
  const CountdownStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CountdownStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CountdownEvent.started()';
}


}




/// @nodoc
mixin _$CountdownState {

/// The time left.
 Countdown get countdown;/// The button that waits for the countdown: enabled once it is over.
 ButtonStatus get actionButton;
/// Create a copy of CountdownState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountdownStateCopyWith<CountdownState> get copyWith => _$CountdownStateCopyWithImpl<CountdownState>(this as CountdownState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CountdownState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountdownState&&(identical(other.countdown, _this.countdown) || other.countdown == _this.countdown)&&(identical(other.actionButton, _this.actionButton) || other.actionButton == _this.actionButton));
}


@override
int get hashCode {
  final _this = this as CountdownState;
  return Object.hash(runtimeType,_this.countdown,_this.actionButton);
}

@override
String toString() {
  final _this = this as CountdownState;
  return 'CountdownState(countdown: ${_this.countdown}, actionButton: ${_this.actionButton})';
}


}

/// @nodoc
abstract mixin class $CountdownStateCopyWith<$Res>  {
  factory $CountdownStateCopyWith(CountdownState value, $Res Function(CountdownState) _then) = _$CountdownStateCopyWithImpl;
@useResult
$Res call({
 Countdown countdown, ButtonStatus actionButton
});




}
/// @nodoc
class _$CountdownStateCopyWithImpl<$Res>
    implements $CountdownStateCopyWith<$Res> {
  _$CountdownStateCopyWithImpl(this._self, this._then);

  final CountdownState _self;
  final $Res Function(CountdownState) _then;

/// Create a copy of CountdownState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? countdown = null,Object? actionButton = null,}) {
  return _then(CountdownState(
countdown: null == countdown ? _self.countdown : countdown // ignore: cast_nullable_to_non_nullable
as Countdown,actionButton: null == actionButton ? _self.actionButton : actionButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}

}



/// @nodoc


class _CountdownState implements CountdownState {
  const _CountdownState({required this.countdown, required this.actionButton});
  

/// The time left.
@override final  Countdown countdown;
/// The button that waits for the countdown: enabled once it is over.
@override final  ButtonStatus actionButton;

/// Create a copy of CountdownState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CountdownStateCopyWith<_CountdownState> get copyWith => __$CountdownStateCopyWithImpl<_CountdownState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CountdownState&&(identical(other.countdown, countdown) || other.countdown == countdown)&&(identical(other.actionButton, actionButton) || other.actionButton == actionButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,countdown,actionButton);
}

@override
String toString() {
    return 'CountdownState(countdown: $countdown, actionButton: $actionButton)';
}


}

/// @nodoc
abstract mixin class _$CountdownStateCopyWith<$Res> implements $CountdownStateCopyWith<$Res> {
  factory _$CountdownStateCopyWith(_CountdownState value, $Res Function(_CountdownState) _then) = __$CountdownStateCopyWithImpl;
@override @useResult
$Res call({
 Countdown countdown, ButtonStatus actionButton
});




}
/// @nodoc
class __$CountdownStateCopyWithImpl<$Res>
    implements _$CountdownStateCopyWith<$Res> {
  __$CountdownStateCopyWithImpl(this._self, this._then);

  final _CountdownState _self;
  final $Res Function(_CountdownState) _then;

/// Create a copy of CountdownState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? countdown = null,Object? actionButton = null,}) {
  return _then(_CountdownState(
countdown: null == countdown ? _self.countdown : countdown // ignore: cast_nullable_to_non_nullable
as Countdown,actionButton: null == actionButton ? _self.actionButton : actionButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}


}

// dart format on
