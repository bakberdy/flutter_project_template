// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'photo_access_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhotoAccessEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoAccessEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoAccessEvent()';
}


}

/// @nodoc
class $PhotoAccessEventCopyWith<$Res>  {
$PhotoAccessEventCopyWith(PhotoAccessEvent _, $Res Function(PhotoAccessEvent) __);
}



/// @nodoc


class _SettingsPressed implements PhotoAccessEvent {
  const _SettingsPressed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingsPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoAccessEvent.settingsPressed()';
}


}




/// @nodoc
mixin _$PhotoAccessState {

/// An error is a failure to open the settings.
 StateStatus get status;/// "Open settings"; loading while they open.
 ButtonStatus get settingsButton;
/// Create a copy of PhotoAccessState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoAccessStateCopyWith<PhotoAccessState> get copyWith => _$PhotoAccessStateCopyWithImpl<PhotoAccessState>(this as PhotoAccessState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhotoAccessState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoAccessState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.settingsButton, _this.settingsButton) || other.settingsButton == _this.settingsButton));
}


@override
int get hashCode {
  final _this = this as PhotoAccessState;
  return Object.hash(runtimeType,_this.status,_this.settingsButton);
}

@override
String toString() {
  final _this = this as PhotoAccessState;
  return 'PhotoAccessState(status: ${_this.status}, settingsButton: ${_this.settingsButton})';
}


}

/// @nodoc
abstract mixin class $PhotoAccessStateCopyWith<$Res>  {
  factory $PhotoAccessStateCopyWith(PhotoAccessState value, $Res Function(PhotoAccessState) _then) = _$PhotoAccessStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, ButtonStatus settingsButton
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$PhotoAccessStateCopyWithImpl<$Res>
    implements $PhotoAccessStateCopyWith<$Res> {
  _$PhotoAccessStateCopyWithImpl(this._self, this._then);

  final PhotoAccessState _self;
  final $Res Function(PhotoAccessState) _then;

/// Create a copy of PhotoAccessState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? settingsButton = null,}) {
  return _then(PhotoAccessState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,settingsButton: null == settingsButton ? _self.settingsButton : settingsButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}
/// Create a copy of PhotoAccessState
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


class _PhotoAccessState implements PhotoAccessState {
  const _PhotoAccessState({this.status = const StateStatus.initial(), this.settingsButton = ButtonStatus.enabled});
  

/// An error is a failure to open the settings.
@override@JsonKey() final  StateStatus status;
/// "Open settings"; loading while they open.
@override@JsonKey() final  ButtonStatus settingsButton;

/// Create a copy of PhotoAccessState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoAccessStateCopyWith<_PhotoAccessState> get copyWith => __$PhotoAccessStateCopyWithImpl<_PhotoAccessState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoAccessState&&(identical(other.status, status) || other.status == status)&&(identical(other.settingsButton, settingsButton) || other.settingsButton == settingsButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,settingsButton);
}

@override
String toString() {
    return 'PhotoAccessState(status: $status, settingsButton: $settingsButton)';
}


}

/// @nodoc
abstract mixin class _$PhotoAccessStateCopyWith<$Res> implements $PhotoAccessStateCopyWith<$Res> {
  factory _$PhotoAccessStateCopyWith(_PhotoAccessState value, $Res Function(_PhotoAccessState) _then) = __$PhotoAccessStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, ButtonStatus settingsButton
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$PhotoAccessStateCopyWithImpl<$Res>
    implements _$PhotoAccessStateCopyWith<$Res> {
  __$PhotoAccessStateCopyWithImpl(this._self, this._then);

  final _PhotoAccessState _self;
  final $Res Function(_PhotoAccessState) _then;

/// Create a copy of PhotoAccessState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? settingsButton = null,}) {
  return _then(_PhotoAccessState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,settingsButton: null == settingsButton ? _self.settingsButton : settingsButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}

/// Create a copy of PhotoAccessState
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
