// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'commercial_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CommercialEvent {

 bool get isCommercial;
/// Create a copy of CommercialEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommercialEventCopyWith<CommercialEvent> get copyWith => _$CommercialEventCopyWithImpl<CommercialEvent>(this as CommercialEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommercialEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommercialEvent&&(identical(other.isCommercial, _this.isCommercial) || other.isCommercial == _this.isCommercial));
}


@override
int get hashCode {
  final _this = this as CommercialEvent;
  return Object.hash(runtimeType,_this.isCommercial);
}

@override
String toString() {
  final _this = this as CommercialEvent;
  return 'CommercialEvent(isCommercial: ${_this.isCommercial})';
}


}

/// @nodoc
abstract mixin class $CommercialEventCopyWith<$Res>  {
  factory $CommercialEventCopyWith(CommercialEvent value, $Res Function(CommercialEvent) _then) = _$CommercialEventCopyWithImpl;
@useResult
$Res call({
 bool isCommercial
});




}
/// @nodoc
class _$CommercialEventCopyWithImpl<$Res>
    implements $CommercialEventCopyWith<$Res> {
  _$CommercialEventCopyWithImpl(this._self, this._then);

  final CommercialEvent _self;
  final $Res Function(CommercialEvent) _then;

/// Create a copy of CommercialEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isCommercial = null,}) {
  return _then(CommercialEvent.changed(
isCommercial: null == isCommercial ? _self.isCommercial : isCommercial // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _Changed implements CommercialEvent {
  const _Changed({required this.isCommercial});
  

@override final  bool isCommercial;

/// Create a copy of CommercialEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangedCopyWith<_Changed> get copyWith => __$ChangedCopyWithImpl<_Changed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Changed&&(identical(other.isCommercial, isCommercial) || other.isCommercial == isCommercial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isCommercial);
}

@override
String toString() {
    return 'CommercialEvent.changed(isCommercial: $isCommercial)';
}


}

/// @nodoc
abstract mixin class _$ChangedCopyWith<$Res> implements $CommercialEventCopyWith<$Res> {
  factory _$ChangedCopyWith(_Changed value, $Res Function(_Changed) _then) = __$ChangedCopyWithImpl;
@override @useResult
$Res call({
 bool isCommercial
});




}
/// @nodoc
class __$ChangedCopyWithImpl<$Res>
    implements _$ChangedCopyWith<$Res> {
  __$ChangedCopyWithImpl(this._self, this._then);

  final _Changed _self;
  final $Res Function(_Changed) _then;

/// Create a copy of CommercialEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isCommercial = null,}) {
  return _then(_Changed(
isCommercial: null == isCommercial ? _self.isCommercial : isCommercial // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$CommercialState {

/// The value being saved; the switch shows it meanwhile.
 bool? get saving;/// The last failed change, shown once.
 Failure? get failure; int get failureSerial;
/// Create a copy of CommercialState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommercialStateCopyWith<CommercialState> get copyWith => _$CommercialStateCopyWithImpl<CommercialState>(this as CommercialState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommercialState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommercialState&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial));
}


@override
int get hashCode {
  final _this = this as CommercialState;
  return Object.hash(runtimeType,_this.saving,_this.failure,_this.failureSerial);
}

@override
String toString() {
  final _this = this as CommercialState;
  return 'CommercialState(saving: ${_this.saving}, failure: ${_this.failure}, failureSerial: ${_this.failureSerial})';
}


}

/// @nodoc
abstract mixin class $CommercialStateCopyWith<$Res>  {
  factory $CommercialStateCopyWith(CommercialState value, $Res Function(CommercialState) _then) = _$CommercialStateCopyWithImpl;
@useResult
$Res call({
 bool? saving, Failure? failure, int failureSerial
});




}
/// @nodoc
class _$CommercialStateCopyWithImpl<$Res>
    implements $CommercialStateCopyWith<$Res> {
  _$CommercialStateCopyWithImpl(this._self, this._then);

  final CommercialState _self;
  final $Res Function(CommercialState) _then;

/// Create a copy of CommercialState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? saving = freezed,Object? failure = freezed,Object? failureSerial = null,}) {
  return _then(CommercialState(
saving: freezed == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _CommercialState implements CommercialState {
  const _CommercialState({this.saving, this.failure, this.failureSerial = 0});
  

/// The value being saved; the switch shows it meanwhile.
@override final  bool? saving;
/// The last failed change, shown once.
@override final  Failure? failure;
@override@JsonKey() final  int failureSerial;

/// Create a copy of CommercialState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommercialStateCopyWith<_CommercialState> get copyWith => __$CommercialStateCopyWithImpl<_CommercialState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommercialState&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,saving,failure,failureSerial);
}

@override
String toString() {
    return 'CommercialState(saving: $saving, failure: $failure, failureSerial: $failureSerial)';
}


}

/// @nodoc
abstract mixin class _$CommercialStateCopyWith<$Res> implements $CommercialStateCopyWith<$Res> {
  factory _$CommercialStateCopyWith(_CommercialState value, $Res Function(_CommercialState) _then) = __$CommercialStateCopyWithImpl;
@override @useResult
$Res call({
 bool? saving, Failure? failure, int failureSerial
});




}
/// @nodoc
class __$CommercialStateCopyWithImpl<$Res>
    implements _$CommercialStateCopyWith<$Res> {
  __$CommercialStateCopyWithImpl(this._self, this._then);

  final _CommercialState _self;
  final $Res Function(_CommercialState) _then;

/// Create a copy of CommercialState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? saving = freezed,Object? failure = freezed,Object? failureSerial = null,}) {
  return _then(_CommercialState(
saving: freezed == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
