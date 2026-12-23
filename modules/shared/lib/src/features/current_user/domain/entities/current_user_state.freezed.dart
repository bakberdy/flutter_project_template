// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'current_user_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CurrentUserState {

 User? get user; StateStatus get status;/// Whether the last load that ended found a guest. A reload then keeps
/// the guest's screens; a first load or a load after an error does not.
 bool get lastSettledWasGuest;/// Counts the times one user was replaced by another directly, so that
/// nothing of the previous account stays mounted.
 int get accountChanges;/// The failure of the last load while no later load succeeded; it stays
/// on screen while a retry runs.
 Failure? get lastFailure;/// The last restriction the API layer reported for this session: the
/// account answer carries the status only.
 AccountRestriction? get restriction;/// Counts the loads that started, so a caller can tell when its own has
/// ended.
 int get loads;
/// Create a copy of CurrentUserState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurrentUserStateCopyWith<CurrentUserState> get copyWith => _$CurrentUserStateCopyWithImpl<CurrentUserState>(this as CurrentUserState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CurrentUserState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CurrentUserState&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.lastSettledWasGuest, _this.lastSettledWasGuest) || other.lastSettledWasGuest == _this.lastSettledWasGuest)&&(identical(other.accountChanges, _this.accountChanges) || other.accountChanges == _this.accountChanges)&&(identical(other.lastFailure, _this.lastFailure) || other.lastFailure == _this.lastFailure)&&(identical(other.restriction, _this.restriction) || other.restriction == _this.restriction)&&(identical(other.loads, _this.loads) || other.loads == _this.loads));
}


@override
int get hashCode {
  final _this = this as CurrentUserState;
  return Object.hash(runtimeType,_this.user,_this.status,_this.lastSettledWasGuest,_this.accountChanges,_this.lastFailure,_this.restriction,_this.loads);
}

@override
String toString() {
  final _this = this as CurrentUserState;
  return 'CurrentUserState(user: ${_this.user}, status: ${_this.status}, lastSettledWasGuest: ${_this.lastSettledWasGuest}, accountChanges: ${_this.accountChanges}, lastFailure: ${_this.lastFailure}, restriction: ${_this.restriction}, loads: ${_this.loads})';
}


}

/// @nodoc
abstract mixin class $CurrentUserStateCopyWith<$Res>  {
  factory $CurrentUserStateCopyWith(CurrentUserState value, $Res Function(CurrentUserState) _then) = _$CurrentUserStateCopyWithImpl;
@useResult
$Res call({
 User? user, StateStatus status, bool lastSettledWasGuest, int accountChanges, Failure? lastFailure, AccountRestriction? restriction, int loads
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$CurrentUserStateCopyWithImpl<$Res>
    implements $CurrentUserStateCopyWith<$Res> {
  _$CurrentUserStateCopyWithImpl(this._self, this._then);

  final CurrentUserState _self;
  final $Res Function(CurrentUserState) _then;

/// Create a copy of CurrentUserState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = freezed,Object? status = null,Object? lastSettledWasGuest = null,Object? accountChanges = null,Object? lastFailure = freezed,Object? restriction = freezed,Object? loads = null,}) {
  return _then(CurrentUserState(
user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,lastSettledWasGuest: null == lastSettledWasGuest ? _self.lastSettledWasGuest : lastSettledWasGuest // ignore: cast_nullable_to_non_nullable
as bool,accountChanges: null == accountChanges ? _self.accountChanges : accountChanges // ignore: cast_nullable_to_non_nullable
as int,lastFailure: freezed == lastFailure ? _self.lastFailure : lastFailure // ignore: cast_nullable_to_non_nullable
as Failure?,restriction: freezed == restriction ? _self.restriction : restriction // ignore: cast_nullable_to_non_nullable
as AccountRestriction?,loads: null == loads ? _self.loads : loads // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of CurrentUserState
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


class _CurrentUserState extends CurrentUserState {
  const _CurrentUserState({this.user, this.status = const StateStatus.initial(), this.lastSettledWasGuest = false, this.accountChanges = 0, this.lastFailure, this.restriction, this.loads = 0}): super._();
  

@override final  User? user;
@override@JsonKey() final  StateStatus status;
/// Whether the last load that ended found a guest. A reload then keeps
/// the guest's screens; a first load or a load after an error does not.
@override@JsonKey() final  bool lastSettledWasGuest;
/// Counts the times one user was replaced by another directly, so that
/// nothing of the previous account stays mounted.
@override@JsonKey() final  int accountChanges;
/// The failure of the last load while no later load succeeded; it stays
/// on screen while a retry runs.
@override final  Failure? lastFailure;
/// The last restriction the API layer reported for this session: the
/// account answer carries the status only.
@override final  AccountRestriction? restriction;
/// Counts the loads that started, so a caller can tell when its own has
/// ended.
@override@JsonKey() final  int loads;

/// Create a copy of CurrentUserState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CurrentUserStateCopyWith<_CurrentUserState> get copyWith => __$CurrentUserStateCopyWithImpl<_CurrentUserState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CurrentUserState&&(identical(other.user, user) || other.user == user)&&(identical(other.status, status) || other.status == status)&&(identical(other.lastSettledWasGuest, lastSettledWasGuest) || other.lastSettledWasGuest == lastSettledWasGuest)&&(identical(other.accountChanges, accountChanges) || other.accountChanges == accountChanges)&&(identical(other.lastFailure, lastFailure) || other.lastFailure == lastFailure)&&(identical(other.restriction, restriction) || other.restriction == restriction)&&(identical(other.loads, loads) || other.loads == loads));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user,status,lastSettledWasGuest,accountChanges,lastFailure,restriction,loads);
}

@override
String toString() {
    return 'CurrentUserState(user: $user, status: $status, lastSettledWasGuest: $lastSettledWasGuest, accountChanges: $accountChanges, lastFailure: $lastFailure, restriction: $restriction, loads: $loads)';
}


}

/// @nodoc
abstract mixin class _$CurrentUserStateCopyWith<$Res> implements $CurrentUserStateCopyWith<$Res> {
  factory _$CurrentUserStateCopyWith(_CurrentUserState value, $Res Function(_CurrentUserState) _then) = __$CurrentUserStateCopyWithImpl;
@override @useResult
$Res call({
 User? user, StateStatus status, bool lastSettledWasGuest, int accountChanges, Failure? lastFailure, AccountRestriction? restriction, int loads
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$CurrentUserStateCopyWithImpl<$Res>
    implements _$CurrentUserStateCopyWith<$Res> {
  __$CurrentUserStateCopyWithImpl(this._self, this._then);

  final _CurrentUserState _self;
  final $Res Function(_CurrentUserState) _then;

/// Create a copy of CurrentUserState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = freezed,Object? status = null,Object? lastSettledWasGuest = null,Object? accountChanges = null,Object? lastFailure = freezed,Object? restriction = freezed,Object? loads = null,}) {
  return _then(_CurrentUserState(
user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,lastSettledWasGuest: null == lastSettledWasGuest ? _self.lastSettledWasGuest : lastSettledWasGuest // ignore: cast_nullable_to_non_nullable
as bool,accountChanges: null == accountChanges ? _self.accountChanges : accountChanges // ignore: cast_nullable_to_non_nullable
as int,lastFailure: freezed == lastFailure ? _self.lastFailure : lastFailure // ignore: cast_nullable_to_non_nullable
as Failure?,restriction: freezed == restriction ? _self.restriction : restriction // ignore: cast_nullable_to_non_nullable
as AccountRestriction?,loads: null == loads ? _self.loads : loads // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of CurrentUserState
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
