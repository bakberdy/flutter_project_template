// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_update_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppUpdateEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdateEvent()';
}


}

/// @nodoc
class $AppUpdateEventCopyWith<$Res>  {
$AppUpdateEventCopyWith(AppUpdateEvent _, $Res Function(AppUpdateEvent) __);
}



/// @nodoc


class _Started implements AppUpdateEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdateEvent.started()';
}


}




/// @nodoc


class _Resumed implements AppUpdateEvent {
  const _Resumed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Resumed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdateEvent.resumed()';
}


}




/// @nodoc


class _Dismissed implements AppUpdateEvent {
  const _Dismissed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Dismissed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdateEvent.dismissed()';
}


}




/// @nodoc


class _OpenStoreRequested implements AppUpdateEvent {
  const _OpenStoreRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenStoreRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdateEvent.openStoreRequested()';
}


}




/// @nodoc
mixin _$AppUpdateState {

 AppUpdate get update;/// The store page could not be opened: the action reads "Try again"
/// (BRQ-01 A24).
 bool get storeFailed;
/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUpdateStateCopyWith<AppUpdateState> get copyWith => _$AppUpdateStateCopyWithImpl<AppUpdateState>(this as AppUpdateState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppUpdateState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateState&&(identical(other.update, _this.update) || other.update == _this.update)&&(identical(other.storeFailed, _this.storeFailed) || other.storeFailed == _this.storeFailed));
}


@override
int get hashCode {
  final _this = this as AppUpdateState;
  return Object.hash(runtimeType,_this.update,_this.storeFailed);
}

@override
String toString() {
  final _this = this as AppUpdateState;
  return 'AppUpdateState(update: ${_this.update}, storeFailed: ${_this.storeFailed})';
}


}

/// @nodoc
abstract mixin class $AppUpdateStateCopyWith<$Res>  {
  factory $AppUpdateStateCopyWith(AppUpdateState value, $Res Function(AppUpdateState) _then) = _$AppUpdateStateCopyWithImpl;
@useResult
$Res call({
 AppUpdate update, bool storeFailed
});


$AppUpdateCopyWith<$Res> get update;

}
/// @nodoc
class _$AppUpdateStateCopyWithImpl<$Res>
    implements $AppUpdateStateCopyWith<$Res> {
  _$AppUpdateStateCopyWithImpl(this._self, this._then);

  final AppUpdateState _self;
  final $Res Function(AppUpdateState) _then;

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? update = null,Object? storeFailed = null,}) {
  return _then(AppUpdateState(
update: null == update ? _self.update : update // ignore: cast_nullable_to_non_nullable
as AppUpdate,storeFailed: null == storeFailed ? _self.storeFailed : storeFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppUpdateCopyWith<$Res> get update {
  
  return $AppUpdateCopyWith<$Res>(_self.update, (value) {
    return _then(_self.copyWith(update: value));
  });
}
}



/// @nodoc


class _AppUpdateState implements AppUpdateState {
  const _AppUpdateState({this.update = const AppUpdate.none(), this.storeFailed = false});
  

@override@JsonKey() final  AppUpdate update;
/// The store page could not be opened: the action reads "Try again"
/// (BRQ-01 A24).
@override@JsonKey() final  bool storeFailed;

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppUpdateStateCopyWith<_AppUpdateState> get copyWith => __$AppUpdateStateCopyWithImpl<_AppUpdateState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppUpdateState&&(identical(other.update, update) || other.update == update)&&(identical(other.storeFailed, storeFailed) || other.storeFailed == storeFailed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,update,storeFailed);
}

@override
String toString() {
    return 'AppUpdateState(update: $update, storeFailed: $storeFailed)';
}


}

/// @nodoc
abstract mixin class _$AppUpdateStateCopyWith<$Res> implements $AppUpdateStateCopyWith<$Res> {
  factory _$AppUpdateStateCopyWith(_AppUpdateState value, $Res Function(_AppUpdateState) _then) = __$AppUpdateStateCopyWithImpl;
@override @useResult
$Res call({
 AppUpdate update, bool storeFailed
});


@override $AppUpdateCopyWith<$Res> get update;

}
/// @nodoc
class __$AppUpdateStateCopyWithImpl<$Res>
    implements _$AppUpdateStateCopyWith<$Res> {
  __$AppUpdateStateCopyWithImpl(this._self, this._then);

  final _AppUpdateState _self;
  final $Res Function(_AppUpdateState) _then;

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? update = null,Object? storeFailed = null,}) {
  return _then(_AppUpdateState(
update: null == update ? _self.update : update // ignore: cast_nullable_to_non_nullable
as AppUpdate,storeFailed: null == storeFailed ? _self.storeFailed : storeFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppUpdateCopyWith<$Res> get update {
  
  return $AppUpdateCopyWith<$Res>(_self.update, (value) {
    return _then(_self.copyWith(update: value));
  });
}
}

// dart format on
