// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'support_contact_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SupportContactEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportContactEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SupportContactEvent()';
}


}

/// @nodoc
class $SupportContactEventCopyWith<$Res>  {
$SupportContactEventCopyWith(SupportContactEvent _, $Res Function(SupportContactEvent) __);
}



/// @nodoc


class _Started implements SupportContactEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SupportContactEvent.started()';
}


}




/// @nodoc


class _ContactPressed implements SupportContactEvent {
  const _ContactPressed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SupportContactEvent.contactPressed()';
}


}




/// @nodoc
mixin _$SupportContactState {

/// The screen's status; an error is a failure to open the contact.
 StateStatus get status;/// The configured contact; null hides the entry.
 SupportContact? get contact;/// The Contact support button.
 ButtonStatus get contactButton;
/// Create a copy of SupportContactState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupportContactStateCopyWith<SupportContactState> get copyWith => _$SupportContactStateCopyWithImpl<SupportContactState>(this as SupportContactState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SupportContactState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportContactState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.contact, _this.contact) || other.contact == _this.contact)&&(identical(other.contactButton, _this.contactButton) || other.contactButton == _this.contactButton));
}


@override
int get hashCode {
  final _this = this as SupportContactState;
  return Object.hash(runtimeType,_this.status,_this.contact,_this.contactButton);
}

@override
String toString() {
  final _this = this as SupportContactState;
  return 'SupportContactState(status: ${_this.status}, contact: ${_this.contact}, contactButton: ${_this.contactButton})';
}


}

/// @nodoc
abstract mixin class $SupportContactStateCopyWith<$Res>  {
  factory $SupportContactStateCopyWith(SupportContactState value, $Res Function(SupportContactState) _then) = _$SupportContactStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, SupportContact? contact, ButtonStatus contactButton
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$SupportContactStateCopyWithImpl<$Res>
    implements $SupportContactStateCopyWith<$Res> {
  _$SupportContactStateCopyWithImpl(this._self, this._then);

  final SupportContactState _self;
  final $Res Function(SupportContactState) _then;

/// Create a copy of SupportContactState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? contact = freezed,Object? contactButton = null,}) {
  return _then(SupportContactState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,contact: freezed == contact ? _self.contact : contact // ignore: cast_nullable_to_non_nullable
as SupportContact?,contactButton: null == contactButton ? _self.contactButton : contactButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}
/// Create a copy of SupportContactState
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


class _SupportContactState implements SupportContactState {
  const _SupportContactState({this.status = const StateStatus.initial(), this.contact, this.contactButton = ButtonStatus.disabled});
  

/// The screen's status; an error is a failure to open the contact.
@override@JsonKey() final  StateStatus status;
/// The configured contact; null hides the entry.
@override final  SupportContact? contact;
/// The Contact support button.
@override@JsonKey() final  ButtonStatus contactButton;

/// Create a copy of SupportContactState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupportContactStateCopyWith<_SupportContactState> get copyWith => __$SupportContactStateCopyWithImpl<_SupportContactState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupportContactState&&(identical(other.status, status) || other.status == status)&&(identical(other.contact, contact) || other.contact == contact)&&(identical(other.contactButton, contactButton) || other.contactButton == contactButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,contact,contactButton);
}

@override
String toString() {
    return 'SupportContactState(status: $status, contact: $contact, contactButton: $contactButton)';
}


}

/// @nodoc
abstract mixin class _$SupportContactStateCopyWith<$Res> implements $SupportContactStateCopyWith<$Res> {
  factory _$SupportContactStateCopyWith(_SupportContactState value, $Res Function(_SupportContactState) _then) = __$SupportContactStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, SupportContact? contact, ButtonStatus contactButton
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$SupportContactStateCopyWithImpl<$Res>
    implements _$SupportContactStateCopyWith<$Res> {
  __$SupportContactStateCopyWithImpl(this._self, this._then);

  final _SupportContactState _self;
  final $Res Function(_SupportContactState) _then;

/// Create a copy of SupportContactState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? contact = freezed,Object? contactButton = null,}) {
  return _then(_SupportContactState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,contact: freezed == contact ? _self.contact : contact // ignore: cast_nullable_to_non_nullable
as SupportContact?,contactButton: null == contactButton ? _self.contactButton : contactButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
  ));
}

/// Create a copy of SupportContactState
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
