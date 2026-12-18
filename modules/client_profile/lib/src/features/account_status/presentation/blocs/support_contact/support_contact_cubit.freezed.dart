// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'support_contact_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SupportContactState {

/// The configured contact; null hides the entry.
 SupportContact? get contact;/// The last failure to open it; [failureSerial] tells a new one from the
/// same.
 Failure? get failure; int get failureSerial;
/// Create a copy of SupportContactState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupportContactStateCopyWith<SupportContactState> get copyWith => _$SupportContactStateCopyWithImpl<SupportContactState>(this as SupportContactState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SupportContactState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportContactState&&(identical(other.contact, _this.contact) || other.contact == _this.contact)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial));
}


@override
int get hashCode {
  final _this = this as SupportContactState;
  return Object.hash(runtimeType,_this.contact,_this.failure,_this.failureSerial);
}

@override
String toString() {
  final _this = this as SupportContactState;
  return 'SupportContactState(contact: ${_this.contact}, failure: ${_this.failure}, failureSerial: ${_this.failureSerial})';
}


}

/// @nodoc
abstract mixin class $SupportContactStateCopyWith<$Res>  {
  factory $SupportContactStateCopyWith(SupportContactState value, $Res Function(SupportContactState) _then) = _$SupportContactStateCopyWithImpl;
@useResult
$Res call({
 SupportContact? contact, Failure? failure, int failureSerial
});




}
/// @nodoc
class _$SupportContactStateCopyWithImpl<$Res>
    implements $SupportContactStateCopyWith<$Res> {
  _$SupportContactStateCopyWithImpl(this._self, this._then);

  final SupportContactState _self;
  final $Res Function(SupportContactState) _then;

/// Create a copy of SupportContactState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? contact = freezed,Object? failure = freezed,Object? failureSerial = null,}) {
  return _then(SupportContactState(
contact: freezed == contact ? _self.contact : contact // ignore: cast_nullable_to_non_nullable
as SupportContact?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _SupportContactState implements SupportContactState {
  const _SupportContactState({this.contact, this.failure, this.failureSerial = 0});
  

/// The configured contact; null hides the entry.
@override final  SupportContact? contact;
/// The last failure to open it; [failureSerial] tells a new one from the
/// same.
@override final  Failure? failure;
@override@JsonKey() final  int failureSerial;

/// Create a copy of SupportContactState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupportContactStateCopyWith<_SupportContactState> get copyWith => __$SupportContactStateCopyWithImpl<_SupportContactState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupportContactState&&(identical(other.contact, contact) || other.contact == contact)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,contact,failure,failureSerial);
}

@override
String toString() {
    return 'SupportContactState(contact: $contact, failure: $failure, failureSerial: $failureSerial)';
}


}

/// @nodoc
abstract mixin class _$SupportContactStateCopyWith<$Res> implements $SupportContactStateCopyWith<$Res> {
  factory _$SupportContactStateCopyWith(_SupportContactState value, $Res Function(_SupportContactState) _then) = __$SupportContactStateCopyWithImpl;
@override @useResult
$Res call({
 SupportContact? contact, Failure? failure, int failureSerial
});




}
/// @nodoc
class __$SupportContactStateCopyWithImpl<$Res>
    implements _$SupportContactStateCopyWith<$Res> {
  __$SupportContactStateCopyWithImpl(this._self, this._then);

  final _SupportContactState _self;
  final $Res Function(_SupportContactState) _then;

/// Create a copy of SupportContactState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? contact = freezed,Object? failure = freezed,Object? failureSerial = null,}) {
  return _then(_SupportContactState(
contact: freezed == contact ? _self.contact : contact // ignore: cast_nullable_to_non_nullable
as SupportContact?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
