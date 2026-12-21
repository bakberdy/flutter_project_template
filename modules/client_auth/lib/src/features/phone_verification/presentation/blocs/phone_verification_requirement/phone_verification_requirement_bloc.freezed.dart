// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'phone_verification_requirement_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhoneVerificationRequirementEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationRequirementEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationRequirementEvent()';
}


}





/// @nodoc


class PhoneVerificationRequested implements PhoneVerificationRequirementEvent {
  const PhoneVerificationRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhoneVerificationRequirementEvent.requested()';
}


}




/// @nodoc


class PhoneVerificationFlowClosed implements PhoneVerificationRequirementEvent {
  const PhoneVerificationFlowClosed({required this.verified});
  

 final  bool verified;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationFlowClosed&&(identical(other.verified, verified) || other.verified == verified));
}


@override
int get hashCode {
    return Object.hash(runtimeType,verified);
}

@override
String toString() {
    return 'PhoneVerificationRequirementEvent.flowClosed(verified: $verified)';
}


}




/// @nodoc
mixin _$PhoneVerificationRequirementState {

 StateStatus get status;/// How many requests were made: a request with the same answer as the
/// last one is still a new state for the widget to react to.
 int get requests;/// The answer to the last request; null before the first one and while
/// the next runs.
 PhoneVerificationCheck? get check;
/// Create a copy of PhoneVerificationRequirementState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhoneVerificationRequirementStateCopyWith<PhoneVerificationRequirementState> get copyWith => _$PhoneVerificationRequirementStateCopyWithImpl<PhoneVerificationRequirementState>(this as PhoneVerificationRequirementState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhoneVerificationRequirementState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneVerificationRequirementState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.requests, _this.requests) || other.requests == _this.requests)&&(identical(other.check, _this.check) || other.check == _this.check));
}


@override
int get hashCode {
  final _this = this as PhoneVerificationRequirementState;
  return Object.hash(runtimeType,_this.status,_this.requests,_this.check);
}

@override
String toString() {
  final _this = this as PhoneVerificationRequirementState;
  return 'PhoneVerificationRequirementState(status: ${_this.status}, requests: ${_this.requests}, check: ${_this.check})';
}


}

/// @nodoc
abstract mixin class $PhoneVerificationRequirementStateCopyWith<$Res>  {
  factory $PhoneVerificationRequirementStateCopyWith(PhoneVerificationRequirementState value, $Res Function(PhoneVerificationRequirementState) _then) = _$PhoneVerificationRequirementStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, int requests, PhoneVerificationCheck? check
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$PhoneVerificationRequirementStateCopyWithImpl<$Res>
    implements $PhoneVerificationRequirementStateCopyWith<$Res> {
  _$PhoneVerificationRequirementStateCopyWithImpl(this._self, this._then);

  final PhoneVerificationRequirementState _self;
  final $Res Function(PhoneVerificationRequirementState) _then;

/// Create a copy of PhoneVerificationRequirementState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? requests = null,Object? check = freezed,}) {
  return _then(PhoneVerificationRequirementState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as int,check: freezed == check ? _self.check : check // ignore: cast_nullable_to_non_nullable
as PhoneVerificationCheck?,
  ));
}
/// Create a copy of PhoneVerificationRequirementState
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


class _PhoneVerificationRequirementState implements PhoneVerificationRequirementState {
  const _PhoneVerificationRequirementState({this.status = const StateStatus.initial(), this.requests = 0, this.check});
  

@override@JsonKey() final  StateStatus status;
/// How many requests were made: a request with the same answer as the
/// last one is still a new state for the widget to react to.
@override@JsonKey() final  int requests;
/// The answer to the last request; null before the first one and while
/// the next runs.
@override final  PhoneVerificationCheck? check;

/// Create a copy of PhoneVerificationRequirementState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhoneVerificationRequirementStateCopyWith<_PhoneVerificationRequirementState> get copyWith => __$PhoneVerificationRequirementStateCopyWithImpl<_PhoneVerificationRequirementState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhoneVerificationRequirementState&&(identical(other.status, status) || other.status == status)&&(identical(other.requests, requests) || other.requests == requests)&&(identical(other.check, check) || other.check == check));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,requests,check);
}

@override
String toString() {
    return 'PhoneVerificationRequirementState(status: $status, requests: $requests, check: $check)';
}


}

/// @nodoc
abstract mixin class _$PhoneVerificationRequirementStateCopyWith<$Res> implements $PhoneVerificationRequirementStateCopyWith<$Res> {
  factory _$PhoneVerificationRequirementStateCopyWith(_PhoneVerificationRequirementState value, $Res Function(_PhoneVerificationRequirementState) _then) = __$PhoneVerificationRequirementStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, int requests, PhoneVerificationCheck? check
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$PhoneVerificationRequirementStateCopyWithImpl<$Res>
    implements _$PhoneVerificationRequirementStateCopyWith<$Res> {
  __$PhoneVerificationRequirementStateCopyWithImpl(this._self, this._then);

  final _PhoneVerificationRequirementState _self;
  final $Res Function(_PhoneVerificationRequirementState) _then;

/// Create a copy of PhoneVerificationRequirementState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? requests = null,Object? check = freezed,}) {
  return _then(_PhoneVerificationRequirementState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as int,check: freezed == check ? _self.check : check // ignore: cast_nullable_to_non_nullable
as PhoneVerificationCheck?,
  ));
}

/// Create a copy of PhoneVerificationRequirementState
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
