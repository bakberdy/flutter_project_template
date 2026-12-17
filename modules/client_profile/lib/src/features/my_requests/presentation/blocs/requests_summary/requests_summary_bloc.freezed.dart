// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'requests_summary_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestsSummaryEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestsSummaryEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestsSummaryEvent()';
}


}

/// @nodoc
class $RequestsSummaryEventCopyWith<$Res>  {
$RequestsSummaryEventCopyWith(RequestsSummaryEvent _, $Res Function(RequestsSummaryEvent) __);
}



/// @nodoc


class _Started implements RequestsSummaryEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestsSummaryEvent.started()';
}


}




/// @nodoc
mixin _$RequestsSummaryState {

/// The number of active requests; null until known. A failed read keeps
/// the last number, or none: the row simply has no counter.
 int? get activeCount;
/// Create a copy of RequestsSummaryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestsSummaryStateCopyWith<RequestsSummaryState> get copyWith => _$RequestsSummaryStateCopyWithImpl<RequestsSummaryState>(this as RequestsSummaryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestsSummaryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestsSummaryState&&(identical(other.activeCount, _this.activeCount) || other.activeCount == _this.activeCount));
}


@override
int get hashCode {
  final _this = this as RequestsSummaryState;
  return Object.hash(runtimeType,_this.activeCount);
}

@override
String toString() {
  final _this = this as RequestsSummaryState;
  return 'RequestsSummaryState(activeCount: ${_this.activeCount})';
}


}

/// @nodoc
abstract mixin class $RequestsSummaryStateCopyWith<$Res>  {
  factory $RequestsSummaryStateCopyWith(RequestsSummaryState value, $Res Function(RequestsSummaryState) _then) = _$RequestsSummaryStateCopyWithImpl;
@useResult
$Res call({
 int? activeCount
});




}
/// @nodoc
class _$RequestsSummaryStateCopyWithImpl<$Res>
    implements $RequestsSummaryStateCopyWith<$Res> {
  _$RequestsSummaryStateCopyWithImpl(this._self, this._then);

  final RequestsSummaryState _self;
  final $Res Function(RequestsSummaryState) _then;

/// Create a copy of RequestsSummaryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? activeCount = freezed,}) {
  return _then(RequestsSummaryState(
activeCount: freezed == activeCount ? _self.activeCount : activeCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc


class _RequestsSummaryState implements RequestsSummaryState {
  const _RequestsSummaryState({this.activeCount});
  

/// The number of active requests; null until known. A failed read keeps
/// the last number, or none: the row simply has no counter.
@override final  int? activeCount;

/// Create a copy of RequestsSummaryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestsSummaryStateCopyWith<_RequestsSummaryState> get copyWith => __$RequestsSummaryStateCopyWithImpl<_RequestsSummaryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestsSummaryState&&(identical(other.activeCount, activeCount) || other.activeCount == activeCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,activeCount);
}

@override
String toString() {
    return 'RequestsSummaryState(activeCount: $activeCount)';
}


}

/// @nodoc
abstract mixin class _$RequestsSummaryStateCopyWith<$Res> implements $RequestsSummaryStateCopyWith<$Res> {
  factory _$RequestsSummaryStateCopyWith(_RequestsSummaryState value, $Res Function(_RequestsSummaryState) _then) = __$RequestsSummaryStateCopyWithImpl;
@override @useResult
$Res call({
 int? activeCount
});




}
/// @nodoc
class __$RequestsSummaryStateCopyWithImpl<$Res>
    implements _$RequestsSummaryStateCopyWith<$Res> {
  __$RequestsSummaryStateCopyWithImpl(this._self, this._then);

  final _RequestsSummaryState _self;
  final $Res Function(_RequestsSummaryState) _then;

/// Create a copy of RequestsSummaryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activeCount = freezed,}) {
  return _then(_RequestsSummaryState(
activeCount: freezed == activeCount ? _self.activeCount : activeCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
