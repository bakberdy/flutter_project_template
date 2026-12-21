// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'phone_verification_link_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhoneVerificationLinkEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationLinkEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationLinkEvent()';
}


}

/// @nodoc
class $PhoneVerificationLinkEventCopyWith<$Res>  {
$PhoneVerificationLinkEventCopyWith(PhoneVerificationLinkEvent _, $Res Function(PhoneVerificationLinkEvent) __);
}



/// @nodoc


class _Confirmed implements PhoneVerificationLinkEvent {
  const _Confirmed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Confirmed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationLinkEvent.confirmed()';
}


}




/// @nodoc
mixin _$PhoneVerificationLinkState {

 PhoneLinkRequired get link; StateStatus get status;/// "Link and sign in": loads while it runs, disabled once linked.
 ButtonStatus get confirmButton;/// Cancel: disabled while the link runs and once it is done.
 ButtonStatus get cancelButton;
/// Create a copy of PhoneVerificationLinkState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhoneVerificationLinkStateCopyWith<PhoneVerificationLinkState> get copyWith => _$PhoneVerificationLinkStateCopyWithImpl<PhoneVerificationLinkState>(this as PhoneVerificationLinkState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhoneVerificationLinkState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationLinkState&&(identical(other.link, _this.link) || other.link == _this.link)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.confirmButton, _this.confirmButton) || other.confirmButton == _this.confirmButton)&&(identical(other.cancelButton, _this.cancelButton) || other.cancelButton == _this.cancelButton));
}


@override
int get hashCode {
  final _this = this as PhoneVerificationLinkState;
  return Object.hash(runtimeType,_this.link,_this.status,_this.confirmButton,_this.cancelButton);
}

@override
String toString() {
  final _this = this as PhoneVerificationLinkState;
  return 'PhoneVerificationLinkState(link: ${_this.link}, status: ${_this.status}, confirmButton: ${_this.confirmButton}, cancelButton: ${_this.cancelButton})';
}


}

/// @nodoc
abstract mixin class $PhoneVerificationLinkStateCopyWith<$Res>  {
  factory $PhoneVerificationLinkStateCopyWith(PhoneVerificationLinkState value, $Res Function(PhoneVerificationLinkState) _then) = _$PhoneVerificationLinkStateCopyWithImpl;
@useResult
$Res call({
 PhoneLinkRequired link, StateStatus status, ButtonStatus confirmButton, ButtonStatus cancelButton
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$PhoneVerificationLinkStateCopyWithImpl<$Res>
    implements $PhoneVerificationLinkStateCopyWith<$Res> {
  _$PhoneVerificationLinkStateCopyWithImpl(this._self, this._then);

  final PhoneVerificationLinkState _self;
  final $Res Function(PhoneVerificationLinkState) _then;

/// Create a copy of PhoneVerificationLinkState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? link = null,Object? status = null,Object? confirmButton = null,Object? cancelButton = null,}) {
  return _then(PhoneVerificationLinkState(
link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as PhoneLinkRequired,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,confirmButton: null == confirmButton ? _self.confirmButton : confirmButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,cancelButton: null == cancelButton ? _self.cancelButton : cancelButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}
/// Create a copy of PhoneVerificationLinkState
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


class _PhoneVerificationLinkState implements PhoneVerificationLinkState {
  const _PhoneVerificationLinkState({required this.link, this.status = const StateStatus.initial(), this.confirmButton = ButtonStatus.enabled, this.cancelButton = ButtonStatus.enabled});
  

@override final  PhoneLinkRequired link;
@override@JsonKey() final  StateStatus status;
/// "Link and sign in": loads while it runs, disabled once linked.
@override@JsonKey() final  ButtonStatus confirmButton;
/// Cancel: disabled while the link runs and once it is done.
@override@JsonKey() final  ButtonStatus cancelButton;

/// Create a copy of PhoneVerificationLinkState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhoneVerificationLinkStateCopyWith<_PhoneVerificationLinkState> get copyWith => __$PhoneVerificationLinkStateCopyWithImpl<_PhoneVerificationLinkState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhoneVerificationLinkState&&(identical(other.link, link) || other.link == link)&&(identical(other.status, status) || other.status == status)&&(identical(other.confirmButton, confirmButton) || other.confirmButton == confirmButton)&&(identical(other.cancelButton, cancelButton) || other.cancelButton == cancelButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,link,status,confirmButton,cancelButton);
}

@override
String toString() {
    return 'PhoneVerificationLinkState(link: $link, status: $status, confirmButton: $confirmButton, cancelButton: $cancelButton)';
}


}

/// @nodoc
abstract mixin class _$PhoneVerificationLinkStateCopyWith<$Res> implements $PhoneVerificationLinkStateCopyWith<$Res> {
  factory _$PhoneVerificationLinkStateCopyWith(_PhoneVerificationLinkState value, $Res Function(_PhoneVerificationLinkState) _then) = __$PhoneVerificationLinkStateCopyWithImpl;
@override @useResult
$Res call({
 PhoneLinkRequired link, StateStatus status, ButtonStatus confirmButton, ButtonStatus cancelButton
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$PhoneVerificationLinkStateCopyWithImpl<$Res>
    implements _$PhoneVerificationLinkStateCopyWith<$Res> {
  __$PhoneVerificationLinkStateCopyWithImpl(this._self, this._then);

  final _PhoneVerificationLinkState _self;
  final $Res Function(_PhoneVerificationLinkState) _then;

/// Create a copy of PhoneVerificationLinkState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? link = null,Object? status = null,Object? confirmButton = null,Object? cancelButton = null,}) {
  return _then(_PhoneVerificationLinkState(
link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as PhoneLinkRequired,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,confirmButton: null == confirmButton ? _self.confirmButton : confirmButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,cancelButton: null == cancelButton ? _self.cancelButton : cancelButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}

/// Create a copy of PhoneVerificationLinkState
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
