// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'own_profile_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OwnProfileEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OwnProfileEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OwnProfileEvent()';
}


}

/// @nodoc
class $OwnProfileEventCopyWith<$Res>  {
$OwnProfileEventCopyWith(OwnProfileEvent _, $Res Function(OwnProfileEvent) __);
}



/// @nodoc


class OwnProfileStarted implements OwnProfileEvent {
  const OwnProfileStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OwnProfileStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OwnProfileEvent.started()';
}


}




/// @nodoc


class OwnProfileRetried implements OwnProfileEvent {
  const OwnProfileRetried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OwnProfileRetried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OwnProfileEvent.retried()';
}


}




/// @nodoc


class OwnProfileLanguageChanged implements OwnProfileEvent {
  const OwnProfileLanguageChanged();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OwnProfileLanguageChanged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OwnProfileEvent.languageChanged()';
}


}




/// @nodoc
mixin _$OwnProfileState {

 StateStatus get status;/// The last profile loaded. A failed refresh keeps it on screen.
 OwnProfile? get profile;/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
 Failure? get failure;
/// Create a copy of OwnProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OwnProfileStateCopyWith<OwnProfileState> get copyWith => _$OwnProfileStateCopyWithImpl<OwnProfileState>(this as OwnProfileState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OwnProfileState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OwnProfileState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as OwnProfileState;
  return Object.hash(runtimeType,_this.status,_this.profile,_this.failure);
}

@override
String toString() {
  final _this = this as OwnProfileState;
  return 'OwnProfileState(status: ${_this.status}, profile: ${_this.profile}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $OwnProfileStateCopyWith<$Res>  {
  factory $OwnProfileStateCopyWith(OwnProfileState value, $Res Function(OwnProfileState) _then) = _$OwnProfileStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, OwnProfile? profile, Failure? failure
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$OwnProfileStateCopyWithImpl<$Res>
    implements $OwnProfileStateCopyWith<$Res> {
  _$OwnProfileStateCopyWithImpl(this._self, this._then);

  final OwnProfileState _self;
  final $Res Function(OwnProfileState) _then;

/// Create a copy of OwnProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? profile = freezed,Object? failure = freezed,}) {
  return _then(OwnProfileState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as OwnProfile?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of OwnProfileState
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


class _OwnProfileState implements OwnProfileState {
  const _OwnProfileState({this.status = const StateStatus.initial(), this.profile, this.failure});
  

@override@JsonKey() final  StateStatus status;
/// The last profile loaded. A failed refresh keeps it on screen.
@override final  OwnProfile? profile;
/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
@override final  Failure? failure;

/// Create a copy of OwnProfileState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OwnProfileStateCopyWith<_OwnProfileState> get copyWith => __$OwnProfileStateCopyWithImpl<_OwnProfileState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OwnProfileState&&(identical(other.status, status) || other.status == status)&&(identical(other.profile, profile) || other.profile == profile)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,profile,failure);
}

@override
String toString() {
    return 'OwnProfileState(status: $status, profile: $profile, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$OwnProfileStateCopyWith<$Res> implements $OwnProfileStateCopyWith<$Res> {
  factory _$OwnProfileStateCopyWith(_OwnProfileState value, $Res Function(_OwnProfileState) _then) = __$OwnProfileStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, OwnProfile? profile, Failure? failure
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$OwnProfileStateCopyWithImpl<$Res>
    implements _$OwnProfileStateCopyWith<$Res> {
  __$OwnProfileStateCopyWithImpl(this._self, this._then);

  final _OwnProfileState _self;
  final $Res Function(_OwnProfileState) _then;

/// Create a copy of OwnProfileState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? profile = freezed,Object? failure = freezed,}) {
  return _then(_OwnProfileState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as OwnProfile?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of OwnProfileState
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
