// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'public_profile_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PublicProfileEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicProfileEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PublicProfileEvent()';
}


}

/// @nodoc
class $PublicProfileEventCopyWith<$Res>  {
$PublicProfileEventCopyWith(PublicProfileEvent _, $Res Function(PublicProfileEvent) __);
}



/// @nodoc


class PublicProfileStarted implements PublicProfileEvent {
  const PublicProfileStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicProfileStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PublicProfileEvent.started()';
}


}




/// @nodoc


class PublicProfileRetried implements PublicProfileEvent {
  const PublicProfileRetried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicProfileRetried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PublicProfileEvent.retried()';
}


}




/// @nodoc
mixin _$PublicProfileState {

 StateStatus get status;/// Set only with a successful load.
 PublicProfile? get profile;/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
 Failure? get failure;
/// Create a copy of PublicProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicProfileStateCopyWith<PublicProfileState> get copyWith => _$PublicProfileStateCopyWithImpl<PublicProfileState>(this as PublicProfileState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PublicProfileState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicProfileState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as PublicProfileState;
  return Object.hash(runtimeType,_this.status,_this.profile,_this.failure);
}

@override
String toString() {
  final _this = this as PublicProfileState;
  return 'PublicProfileState(status: ${_this.status}, profile: ${_this.profile}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $PublicProfileStateCopyWith<$Res>  {
  factory $PublicProfileStateCopyWith(PublicProfileState value, $Res Function(PublicProfileState) _then) = _$PublicProfileStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, PublicProfile? profile, Failure? failure
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$PublicProfileStateCopyWithImpl<$Res>
    implements $PublicProfileStateCopyWith<$Res> {
  _$PublicProfileStateCopyWithImpl(this._self, this._then);

  final PublicProfileState _self;
  final $Res Function(PublicProfileState) _then;

/// Create a copy of PublicProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? profile = freezed,Object? failure = freezed,}) {
  return _then(PublicProfileState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as PublicProfile?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of PublicProfileState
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


class _PublicProfileState implements PublicProfileState {
  const _PublicProfileState({this.status = const StateStatus.initial(), this.profile, this.failure});
  

@override@JsonKey() final  StateStatus status;
/// Set only with a successful load.
@override final  PublicProfile? profile;
/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
@override final  Failure? failure;

/// Create a copy of PublicProfileState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicProfileStateCopyWith<_PublicProfileState> get copyWith => __$PublicProfileStateCopyWithImpl<_PublicProfileState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicProfileState&&(identical(other.status, status) || other.status == status)&&(identical(other.profile, profile) || other.profile == profile)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,profile,failure);
}

@override
String toString() {
    return 'PublicProfileState(status: $status, profile: $profile, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$PublicProfileStateCopyWith<$Res> implements $PublicProfileStateCopyWith<$Res> {
  factory _$PublicProfileStateCopyWith(_PublicProfileState value, $Res Function(_PublicProfileState) _then) = __$PublicProfileStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, PublicProfile? profile, Failure? failure
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$PublicProfileStateCopyWithImpl<$Res>
    implements _$PublicProfileStateCopyWith<$Res> {
  __$PublicProfileStateCopyWithImpl(this._self, this._then);

  final _PublicProfileState _self;
  final $Res Function(_PublicProfileState) _then;

/// Create a copy of PublicProfileState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? profile = freezed,Object? failure = freezed,}) {
  return _then(_PublicProfileState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as PublicProfile?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of PublicProfileState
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
