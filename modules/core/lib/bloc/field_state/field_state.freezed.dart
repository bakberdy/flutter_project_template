// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'field_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FieldState<T> {

 T get value; FieldStatus get status;/// Why the value is invalid; the widget shows its localized text.
 Failure? get failure; bool get isDirty; bool get enabled;
/// Create a copy of FieldState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldStateCopyWith<T, FieldState<T>> get copyWith => _$FieldStateCopyWithImpl<T, FieldState<T>>(this as FieldState<T>, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FieldState<T>;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldState<T>&&const DeepCollectionEquality().equals(other.value, _this.value)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.isDirty, _this.isDirty) || other.isDirty == _this.isDirty)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled));
}


@override
int get hashCode {
  final _this = this as FieldState<T>;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.value),_this.status,_this.failure,_this.isDirty,_this.enabled);
}

@override
String toString() {
  final _this = this as FieldState<T>;
  return 'FieldState<$T>(value: ${_this.value}, status: ${_this.status}, failure: ${_this.failure}, isDirty: ${_this.isDirty}, enabled: ${_this.enabled})';
}


}

/// @nodoc
abstract mixin class $FieldStateCopyWith<T,$Res>  {
  factory $FieldStateCopyWith(FieldState<T> value, $Res Function(FieldState<T>) _then) = _$FieldStateCopyWithImpl;
@useResult
$Res call({
 T value, FieldStatus status, Failure? failure, bool isDirty, bool enabled
});




}
/// @nodoc
class _$FieldStateCopyWithImpl<T,$Res>
    implements $FieldStateCopyWith<T, $Res> {
  _$FieldStateCopyWithImpl(this._self, this._then);

  final FieldState<T> _self;
  final $Res Function(FieldState<T>) _then;

/// Create a copy of FieldState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? status = null,Object? failure = freezed,Object? isDirty = null,Object? enabled = null,}) {
  return _then(FieldState(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as T,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FieldStatus,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,isDirty: null == isDirty ? _self.isDirty : isDirty // ignore: cast_nullable_to_non_nullable
as bool,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _FieldState<T> implements FieldState<T> {
  const _FieldState({required this.value, this.status = FieldStatus.pure, this.failure, this.isDirty = false, this.enabled = true});
  

@override final  T value;
@override@JsonKey() final  FieldStatus status;
/// Why the value is invalid; the widget shows its localized text.
@override final  Failure? failure;
@override@JsonKey() final  bool isDirty;
@override@JsonKey() final  bool enabled;

/// Create a copy of FieldState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FieldStateCopyWith<T, _FieldState<T>> get copyWith => __$FieldStateCopyWithImpl<T, _FieldState<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FieldState<T>&&const DeepCollectionEquality().equals(other.value, value)&&(identical(other.status, status) || other.status == status)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.isDirty, isDirty) || other.isDirty == isDirty)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(value),status,failure,isDirty,enabled);
}

@override
String toString() {
    return 'FieldState<$T>(value: $value, status: $status, failure: $failure, isDirty: $isDirty, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$FieldStateCopyWith<T,$Res> implements $FieldStateCopyWith<T, $Res> {
  factory _$FieldStateCopyWith(_FieldState<T> value, $Res Function(_FieldState<T>) _then) = __$FieldStateCopyWithImpl;
@override @useResult
$Res call({
 T value, FieldStatus status, Failure? failure, bool isDirty, bool enabled
});




}
/// @nodoc
class __$FieldStateCopyWithImpl<T,$Res>
    implements _$FieldStateCopyWith<T, $Res> {
  __$FieldStateCopyWithImpl(this._self, this._then);

  final _FieldState<T> _self;
  final $Res Function(_FieldState<T>) _then;

/// Create a copy of FieldState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? status = null,Object? failure = freezed,Object? isDirty = null,Object? enabled = null,}) {
  return _then(_FieldState<T>(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as T,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FieldStatus,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,isDirty: null == isDirty ? _self.isDirty : isDirty // ignore: cast_nullable_to_non_nullable
as bool,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
