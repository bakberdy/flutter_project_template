// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_detail_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestDetailEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestDetailEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestDetailEvent()';
}


}

/// @nodoc
class $RequestDetailEventCopyWith<$Res>  {
$RequestDetailEventCopyWith(RequestDetailEvent _, $Res Function(RequestDetailEvent) __);
}



/// @nodoc


class _Started implements RequestDetailEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestDetailEvent.started()';
}


}




/// @nodoc
mixin _$RequestDetailState {

 StateStatus get status;/// The request; null until loaded.
 RequestDetail? get detail;/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
 Failure? get failure;
/// Create a copy of RequestDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestDetailStateCopyWith<RequestDetailState> get copyWith => _$RequestDetailStateCopyWithImpl<RequestDetailState>(this as RequestDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestDetailState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.detail, _this.detail) || other.detail == _this.detail)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as RequestDetailState;
  return Object.hash(runtimeType,_this.status,_this.detail,_this.failure);
}

@override
String toString() {
  final _this = this as RequestDetailState;
  return 'RequestDetailState(status: ${_this.status}, detail: ${_this.detail}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $RequestDetailStateCopyWith<$Res>  {
  factory $RequestDetailStateCopyWith(RequestDetailState value, $Res Function(RequestDetailState) _then) = _$RequestDetailStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, RequestDetail? detail, Failure? failure
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$RequestDetailStateCopyWithImpl<$Res>
    implements $RequestDetailStateCopyWith<$Res> {
  _$RequestDetailStateCopyWithImpl(this._self, this._then);

  final RequestDetailState _self;
  final $Res Function(RequestDetailState) _then;

/// Create a copy of RequestDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? detail = freezed,Object? failure = freezed,}) {
  return _then(RequestDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as RequestDetail?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of RequestDetailState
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


class _RequestDetailState implements RequestDetailState {
  const _RequestDetailState({this.status = const StateStatus.initial(), this.detail, this.failure});
  

@override@JsonKey() final  StateStatus status;
/// The request; null until loaded.
@override final  RequestDetail? detail;
/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
@override final  Failure? failure;

/// Create a copy of RequestDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestDetailStateCopyWith<_RequestDetailState> get copyWith => __$RequestDetailStateCopyWithImpl<_RequestDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestDetailState&&(identical(other.status, status) || other.status == status)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,detail,failure);
}

@override
String toString() {
    return 'RequestDetailState(status: $status, detail: $detail, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$RequestDetailStateCopyWith<$Res> implements $RequestDetailStateCopyWith<$Res> {
  factory _$RequestDetailStateCopyWith(_RequestDetailState value, $Res Function(_RequestDetailState) _then) = __$RequestDetailStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, RequestDetail? detail, Failure? failure
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$RequestDetailStateCopyWithImpl<$Res>
    implements _$RequestDetailStateCopyWith<$Res> {
  __$RequestDetailStateCopyWithImpl(this._self, this._then);

  final _RequestDetailState _self;
  final $Res Function(_RequestDetailState) _then;

/// Create a copy of RequestDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? detail = freezed,Object? failure = freezed,}) {
  return _then(_RequestDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as RequestDetail?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of RequestDetailState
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
