// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'browser_sign_in_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BrowserSignInEvent {

 SignInMode get mode;
/// Create a copy of BrowserSignInEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrowserSignInEventCopyWith<BrowserSignInEvent> get copyWith => _$BrowserSignInEventCopyWithImpl<BrowserSignInEvent>(this as BrowserSignInEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BrowserSignInEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrowserSignInEvent&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}


@override
int get hashCode {
  final _this = this as BrowserSignInEvent;
  return Object.hash(runtimeType,_this.mode);
}

@override
String toString() {
  final _this = this as BrowserSignInEvent;
  return 'BrowserSignInEvent(mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $BrowserSignInEventCopyWith<$Res>  {
  factory $BrowserSignInEventCopyWith(BrowserSignInEvent value, $Res Function(BrowserSignInEvent) _then) = _$BrowserSignInEventCopyWithImpl;
@useResult
$Res call({
 SignInMode mode
});




}
/// @nodoc
class _$BrowserSignInEventCopyWithImpl<$Res>
    implements $BrowserSignInEventCopyWith<$Res> {
  _$BrowserSignInEventCopyWithImpl(this._self, this._then);

  final BrowserSignInEvent _self;
  final $Res Function(BrowserSignInEvent) _then;

/// Create a copy of BrowserSignInEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,}) {
  return _then(BrowserSignInEvent.requested(
null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as SignInMode,
  ));
}

}



/// @nodoc


class _Requested implements BrowserSignInEvent {
  const _Requested(this.mode);
  

@override final  SignInMode mode;

/// Create a copy of BrowserSignInEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestedCopyWith<_Requested> get copyWith => __$RequestedCopyWithImpl<_Requested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Requested&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode);
}

@override
String toString() {
    return 'BrowserSignInEvent.requested(mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$RequestedCopyWith<$Res> implements $BrowserSignInEventCopyWith<$Res> {
  factory _$RequestedCopyWith(_Requested value, $Res Function(_Requested) _then) = __$RequestedCopyWithImpl;
@override @useResult
$Res call({
 SignInMode mode
});




}
/// @nodoc
class __$RequestedCopyWithImpl<$Res>
    implements _$RequestedCopyWith<$Res> {
  __$RequestedCopyWithImpl(this._self, this._then);

  final _Requested _self;
  final $Res Function(_Requested) _then;

/// Create a copy of BrowserSignInEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,}) {
  return _then(_Requested(
null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as SignInMode,
  ));
}


}

/// @nodoc
mixin _$BrowserSignInState {

/// The sign-in in the browser.
 StateStatus get status;/// "Sign in".
 ButtonStatus get signInButton;/// "Create account".
 ButtonStatus get registerButton;
/// Create a copy of BrowserSignInState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrowserSignInStateCopyWith<BrowserSignInState> get copyWith => _$BrowserSignInStateCopyWithImpl<BrowserSignInState>(this as BrowserSignInState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BrowserSignInState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrowserSignInState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.signInButton, _this.signInButton) || other.signInButton == _this.signInButton)&&(identical(other.registerButton, _this.registerButton) || other.registerButton == _this.registerButton));
}


@override
int get hashCode {
  final _this = this as BrowserSignInState;
  return Object.hash(runtimeType,_this.status,_this.signInButton,_this.registerButton);
}

@override
String toString() {
  final _this = this as BrowserSignInState;
  return 'BrowserSignInState(status: ${_this.status}, signInButton: ${_this.signInButton}, registerButton: ${_this.registerButton})';
}


}

/// @nodoc
abstract mixin class $BrowserSignInStateCopyWith<$Res>  {
  factory $BrowserSignInStateCopyWith(BrowserSignInState value, $Res Function(BrowserSignInState) _then) = _$BrowserSignInStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, ButtonStatus signInButton, ButtonStatus registerButton
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$BrowserSignInStateCopyWithImpl<$Res>
    implements $BrowserSignInStateCopyWith<$Res> {
  _$BrowserSignInStateCopyWithImpl(this._self, this._then);

  final BrowserSignInState _self;
  final $Res Function(BrowserSignInState) _then;

/// Create a copy of BrowserSignInState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? signInButton = null,Object? registerButton = null,}) {
  return _then(BrowserSignInState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,signInButton: null == signInButton ? _self.signInButton : signInButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,registerButton: null == registerButton ? _self.registerButton : registerButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}
/// Create a copy of BrowserSignInState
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


class _BrowserSignInState implements BrowserSignInState {
  const _BrowserSignInState({this.status = const StateStatus.initial(), this.signInButton = ButtonStatus.enabled, this.registerButton = ButtonStatus.enabled});
  

/// The sign-in in the browser.
@override@JsonKey() final  StateStatus status;
/// "Sign in".
@override@JsonKey() final  ButtonStatus signInButton;
/// "Create account".
@override@JsonKey() final  ButtonStatus registerButton;

/// Create a copy of BrowserSignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BrowserSignInStateCopyWith<_BrowserSignInState> get copyWith => __$BrowserSignInStateCopyWithImpl<_BrowserSignInState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BrowserSignInState&&(identical(other.status, status) || other.status == status)&&(identical(other.signInButton, signInButton) || other.signInButton == signInButton)&&(identical(other.registerButton, registerButton) || other.registerButton == registerButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,signInButton,registerButton);
}

@override
String toString() {
    return 'BrowserSignInState(status: $status, signInButton: $signInButton, registerButton: $registerButton)';
}


}

/// @nodoc
abstract mixin class _$BrowserSignInStateCopyWith<$Res> implements $BrowserSignInStateCopyWith<$Res> {
  factory _$BrowserSignInStateCopyWith(_BrowserSignInState value, $Res Function(_BrowserSignInState) _then) = __$BrowserSignInStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, ButtonStatus signInButton, ButtonStatus registerButton
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$BrowserSignInStateCopyWithImpl<$Res>
    implements _$BrowserSignInStateCopyWith<$Res> {
  __$BrowserSignInStateCopyWithImpl(this._self, this._then);

  final _BrowserSignInState _self;
  final $Res Function(_BrowserSignInState) _then;

/// Create a copy of BrowserSignInState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? signInButton = null,Object? registerButton = null,}) {
  return _then(_BrowserSignInState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,signInButton: null == signInButton ? _self.signInButton : signInButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,registerButton: null == registerButton ? _self.registerButton : registerButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}

/// Create a copy of BrowserSignInState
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
