// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'change_sign_in_detail_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChangeSignInDetailEvent {

 SignInDetail get detail; String? get userId;
/// Create a copy of ChangeSignInDetailEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangeSignInDetailEventCopyWith<ChangeSignInDetailEvent> get copyWith => _$ChangeSignInDetailEventCopyWithImpl<ChangeSignInDetailEvent>(this as ChangeSignInDetailEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChangeSignInDetailEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangeSignInDetailEvent&&(identical(other.detail, _this.detail) || other.detail == _this.detail)&&(identical(other.userId, _this.userId) || other.userId == _this.userId));
}


@override
int get hashCode {
  final _this = this as ChangeSignInDetailEvent;
  return Object.hash(runtimeType,_this.detail,_this.userId);
}

@override
String toString() {
  final _this = this as ChangeSignInDetailEvent;
  return 'ChangeSignInDetailEvent(detail: ${_this.detail}, userId: ${_this.userId})';
}


}

/// @nodoc
abstract mixin class $ChangeSignInDetailEventCopyWith<$Res>  {
  factory $ChangeSignInDetailEventCopyWith(ChangeSignInDetailEvent value, $Res Function(ChangeSignInDetailEvent) _then) = _$ChangeSignInDetailEventCopyWithImpl;
@useResult
$Res call({
 SignInDetail detail, String? userId
});




}
/// @nodoc
class _$ChangeSignInDetailEventCopyWithImpl<$Res>
    implements $ChangeSignInDetailEventCopyWith<$Res> {
  _$ChangeSignInDetailEventCopyWithImpl(this._self, this._then);

  final ChangeSignInDetailEvent _self;
  final $Res Function(ChangeSignInDetailEvent) _then;

/// Create a copy of ChangeSignInDetailEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? detail = null,Object? userId = freezed,}) {
  return _then(ChangeSignInDetailEvent.requested(
null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as SignInDetail,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc


class _Requested implements ChangeSignInDetailEvent {
  const _Requested(this.detail, {required this.userId});
  

@override final  SignInDetail detail;
@override final  String? userId;

/// Create a copy of ChangeSignInDetailEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestedCopyWith<_Requested> get copyWith => __$RequestedCopyWithImpl<_Requested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Requested&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,detail,userId);
}

@override
String toString() {
    return 'ChangeSignInDetailEvent.requested(detail: $detail, userId: $userId)';
}


}

/// @nodoc
abstract mixin class _$RequestedCopyWith<$Res> implements $ChangeSignInDetailEventCopyWith<$Res> {
  factory _$RequestedCopyWith(_Requested value, $Res Function(_Requested) _then) = __$RequestedCopyWithImpl;
@override @useResult
$Res call({
 SignInDetail detail, String? userId
});




}
/// @nodoc
class __$RequestedCopyWithImpl<$Res>
    implements _$RequestedCopyWith<$Res> {
  __$RequestedCopyWithImpl(this._self, this._then);

  final _Requested _self;
  final $Res Function(_Requested) _then;

/// Create a copy of ChangeSignInDetailEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? detail = null,Object? userId = freezed,}) {
  return _then(_Requested(
null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as SignInDetail,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ChangeSignInDetailState {

/// The change in the browser; success once the page reported it.
 StateStatus get status;/// "Continue in browser", loading while the browser is open.
 ButtonStatus get continueButton;
/// Create a copy of ChangeSignInDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangeSignInDetailStateCopyWith<ChangeSignInDetailState> get copyWith => _$ChangeSignInDetailStateCopyWithImpl<ChangeSignInDetailState>(this as ChangeSignInDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChangeSignInDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangeSignInDetailState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.continueButton, _this.continueButton) || other.continueButton == _this.continueButton));
}


@override
int get hashCode {
  final _this = this as ChangeSignInDetailState;
  return Object.hash(runtimeType,_this.status,_this.continueButton);
}

@override
String toString() {
  final _this = this as ChangeSignInDetailState;
  return 'ChangeSignInDetailState(status: ${_this.status}, continueButton: ${_this.continueButton})';
}


}

/// @nodoc
abstract mixin class $ChangeSignInDetailStateCopyWith<$Res>  {
  factory $ChangeSignInDetailStateCopyWith(ChangeSignInDetailState value, $Res Function(ChangeSignInDetailState) _then) = _$ChangeSignInDetailStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, ButtonStatus continueButton
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$ChangeSignInDetailStateCopyWithImpl<$Res>
    implements $ChangeSignInDetailStateCopyWith<$Res> {
  _$ChangeSignInDetailStateCopyWithImpl(this._self, this._then);

  final ChangeSignInDetailState _self;
  final $Res Function(ChangeSignInDetailState) _then;

/// Create a copy of ChangeSignInDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? continueButton = null,}) {
  return _then(ChangeSignInDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,continueButton: null == continueButton ? _self.continueButton : continueButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}
/// Create a copy of ChangeSignInDetailState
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


class _ChangeSignInDetailState implements ChangeSignInDetailState {
  const _ChangeSignInDetailState({this.status = const StateStatus.initial(), this.continueButton = ButtonStatus.enabled});
  

/// The change in the browser; success once the page reported it.
@override@JsonKey() final  StateStatus status;
/// "Continue in browser", loading while the browser is open.
@override@JsonKey() final  ButtonStatus continueButton;

/// Create a copy of ChangeSignInDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangeSignInDetailStateCopyWith<_ChangeSignInDetailState> get copyWith => __$ChangeSignInDetailStateCopyWithImpl<_ChangeSignInDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChangeSignInDetailState&&(identical(other.status, status) || other.status == status)&&(identical(other.continueButton, continueButton) || other.continueButton == continueButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,continueButton);
}

@override
String toString() {
    return 'ChangeSignInDetailState(status: $status, continueButton: $continueButton)';
}


}

/// @nodoc
abstract mixin class _$ChangeSignInDetailStateCopyWith<$Res> implements $ChangeSignInDetailStateCopyWith<$Res> {
  factory _$ChangeSignInDetailStateCopyWith(_ChangeSignInDetailState value, $Res Function(_ChangeSignInDetailState) _then) = __$ChangeSignInDetailStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, ButtonStatus continueButton
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$ChangeSignInDetailStateCopyWithImpl<$Res>
    implements _$ChangeSignInDetailStateCopyWith<$Res> {
  __$ChangeSignInDetailStateCopyWithImpl(this._self, this._then);

  final _ChangeSignInDetailState _self;
  final $Res Function(_ChangeSignInDetailState) _then;

/// Create a copy of ChangeSignInDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? continueButton = null,}) {
  return _then(_ChangeSignInDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,continueButton: null == continueButton ? _self.continueButton : continueButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}

/// Create a copy of ChangeSignInDetailState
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
