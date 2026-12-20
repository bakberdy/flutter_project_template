// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_provider_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthProviderEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthProviderEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthProviderEvent()';
}


}

/// @nodoc
class $AuthProviderEventCopyWith<$Res>  {
$AuthProviderEventCopyWith(AuthProviderEvent _, $Res Function(AuthProviderEvent) __);
}



/// @nodoc


class _AppleRequested implements AuthProviderEvent {
  const _AppleRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppleRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthProviderEvent.appleRequested()';
}


}




/// @nodoc


class _GoogleRequested implements AuthProviderEvent {
  const _GoogleRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GoogleRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthProviderEvent.googleRequested()';
}


}




/// @nodoc


class _FollowUpClosed implements AuthProviderEvent {
  const _FollowUpClosed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FollowUpClosed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthProviderEvent.followUpClosed()';
}


}




/// @nodoc
mixin _$AuthProviderState {

/// The Apple button is shown (iOS only).
 bool get appleAvailable;/// The Google button is shown (its client id is configured).
 bool get googleAvailable; StateStatus get status;/// The provider of the running or last sign-in.
 IdentityProvider? get provider;/// Set once a sign-in succeeded.
 SignInOutcome? get outcome;
/// Create a copy of AuthProviderState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthProviderStateCopyWith<AuthProviderState> get copyWith => _$AuthProviderStateCopyWithImpl<AuthProviderState>(this as AuthProviderState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthProviderState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthProviderState&&(identical(other.appleAvailable, _this.appleAvailable) || other.appleAvailable == _this.appleAvailable)&&(identical(other.googleAvailable, _this.googleAvailable) || other.googleAvailable == _this.googleAvailable)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome));
}


@override
int get hashCode {
  final _this = this as AuthProviderState;
  return Object.hash(runtimeType,_this.appleAvailable,_this.googleAvailable,_this.status,_this.provider,_this.outcome);
}

@override
String toString() {
  final _this = this as AuthProviderState;
  return 'AuthProviderState(appleAvailable: ${_this.appleAvailable}, googleAvailable: ${_this.googleAvailable}, status: ${_this.status}, provider: ${_this.provider}, outcome: ${_this.outcome})';
}


}

/// @nodoc
abstract mixin class $AuthProviderStateCopyWith<$Res>  {
  factory $AuthProviderStateCopyWith(AuthProviderState value, $Res Function(AuthProviderState) _then) = _$AuthProviderStateCopyWithImpl;
@useResult
$Res call({
 bool appleAvailable, bool googleAvailable, StateStatus status, IdentityProvider? provider, SignInOutcome? outcome
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$AuthProviderStateCopyWithImpl<$Res>
    implements $AuthProviderStateCopyWith<$Res> {
  _$AuthProviderStateCopyWithImpl(this._self, this._then);

  final AuthProviderState _self;
  final $Res Function(AuthProviderState) _then;

/// Create a copy of AuthProviderState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appleAvailable = null,Object? googleAvailable = null,Object? status = null,Object? provider = freezed,Object? outcome = freezed,}) {
  return _then(AuthProviderState(
appleAvailable: null == appleAvailable ? _self.appleAvailable : appleAvailable // ignore: cast_nullable_to_non_nullable
as bool,googleAvailable: null == googleAvailable ? _self.googleAvailable : googleAvailable // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as IdentityProvider?,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SignInOutcome?,
  ));
}
/// Create a copy of AuthProviderState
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


class _AuthProviderState implements AuthProviderState {
  const _AuthProviderState({required this.appleAvailable, required this.googleAvailable, this.status = const StateStatus.initial(), this.provider, this.outcome});
  

/// The Apple button is shown (iOS only).
@override final  bool appleAvailable;
/// The Google button is shown (its client id is configured).
@override final  bool googleAvailable;
@override@JsonKey() final  StateStatus status;
/// The provider of the running or last sign-in.
@override final  IdentityProvider? provider;
/// Set once a sign-in succeeded.
@override final  SignInOutcome? outcome;

/// Create a copy of AuthProviderState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthProviderStateCopyWith<_AuthProviderState> get copyWith => __$AuthProviderStateCopyWithImpl<_AuthProviderState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthProviderState&&(identical(other.appleAvailable, appleAvailable) || other.appleAvailable == appleAvailable)&&(identical(other.googleAvailable, googleAvailable) || other.googleAvailable == googleAvailable)&&(identical(other.status, status) || other.status == status)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.outcome, outcome) || other.outcome == outcome));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appleAvailable,googleAvailable,status,provider,outcome);
}

@override
String toString() {
    return 'AuthProviderState(appleAvailable: $appleAvailable, googleAvailable: $googleAvailable, status: $status, provider: $provider, outcome: $outcome)';
}


}

/// @nodoc
abstract mixin class _$AuthProviderStateCopyWith<$Res> implements $AuthProviderStateCopyWith<$Res> {
  factory _$AuthProviderStateCopyWith(_AuthProviderState value, $Res Function(_AuthProviderState) _then) = __$AuthProviderStateCopyWithImpl;
@override @useResult
$Res call({
 bool appleAvailable, bool googleAvailable, StateStatus status, IdentityProvider? provider, SignInOutcome? outcome
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$AuthProviderStateCopyWithImpl<$Res>
    implements _$AuthProviderStateCopyWith<$Res> {
  __$AuthProviderStateCopyWithImpl(this._self, this._then);

  final _AuthProviderState _self;
  final $Res Function(_AuthProviderState) _then;

/// Create a copy of AuthProviderState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appleAvailable = null,Object? googleAvailable = null,Object? status = null,Object? provider = freezed,Object? outcome = freezed,}) {
  return _then(_AuthProviderState(
appleAvailable: null == appleAvailable ? _self.appleAvailable : appleAvailable // ignore: cast_nullable_to_non_nullable
as bool,googleAvailable: null == googleAvailable ? _self.googleAvailable : googleAvailable // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as IdentityProvider?,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SignInOutcome?,
  ));
}

/// Create a copy of AuthProviderState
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
