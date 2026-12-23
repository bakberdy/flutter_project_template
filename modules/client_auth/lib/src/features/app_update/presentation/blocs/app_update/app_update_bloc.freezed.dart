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


class _Started implements AppUpdateEvent, AppUpdateNoticeEvent {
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


class _Resumed implements AppUpdateEvent, AppUpdateNoticeEvent {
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


class _Dismissed implements AppUpdateEvent, AppUpdateNoticeEvent {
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

 AppUpdate get update;/// What the checks have learned so far.
 AppUpdateCheck get check;/// The version whose banner was dismissed in this run.
 String? get dismissedVersion;/// The store page could not be opened: the action reads "Try again"
 bool get storeFailed;/// "Update" or "Try again"; loading while the store page opens.
 ButtonStatus get updateButton;
/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUpdateStateCopyWith<AppUpdateState> get copyWith => _$AppUpdateStateCopyWithImpl<AppUpdateState>(this as AppUpdateState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppUpdateState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateState&&(identical(other.update, _this.update) || other.update == _this.update)&&(identical(other.check, _this.check) || other.check == _this.check)&&(identical(other.dismissedVersion, _this.dismissedVersion) || other.dismissedVersion == _this.dismissedVersion)&&(identical(other.storeFailed, _this.storeFailed) || other.storeFailed == _this.storeFailed)&&(identical(other.updateButton, _this.updateButton) || other.updateButton == _this.updateButton));
}


@override
int get hashCode {
  final _this = this as AppUpdateState;
  return Object.hash(runtimeType,_this.update,_this.check,_this.dismissedVersion,_this.storeFailed,_this.updateButton);
}

@override
String toString() {
  final _this = this as AppUpdateState;
  return 'AppUpdateState(update: ${_this.update}, check: ${_this.check}, dismissedVersion: ${_this.dismissedVersion}, storeFailed: ${_this.storeFailed}, updateButton: ${_this.updateButton})';
}


}

/// @nodoc
abstract mixin class $AppUpdateStateCopyWith<$Res>  {
  factory $AppUpdateStateCopyWith(AppUpdateState value, $Res Function(AppUpdateState) _then) = _$AppUpdateStateCopyWithImpl;
@useResult
$Res call({
 AppUpdate update, AppUpdateCheck check, String? dismissedVersion, bool storeFailed, ButtonStatus updateButton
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
@pragma('vm:prefer-inline') @override $Res call({Object? update = null,Object? check = null,Object? dismissedVersion = freezed,Object? storeFailed = null,Object? updateButton = null,}) {
  return _then(AppUpdateState(
update: null == update ? _self.update : update // ignore: cast_nullable_to_non_nullable
as AppUpdate,check: null == check ? _self.check : check // ignore: cast_nullable_to_non_nullable
as AppUpdateCheck,dismissedVersion: freezed == dismissedVersion ? _self.dismissedVersion : dismissedVersion // ignore: cast_nullable_to_non_nullable
as String?,storeFailed: null == storeFailed ? _self.storeFailed : storeFailed // ignore: cast_nullable_to_non_nullable
as bool,updateButton: null == updateButton ? _self.updateButton : updateButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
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
  const _AppUpdateState({this.update = const AppUpdate.none(), this.check = const AppUpdateCheck(), this.dismissedVersion, this.storeFailed = false, this.updateButton = ButtonStatus.enabled});
  

@override@JsonKey() final  AppUpdate update;
/// What the checks have learned so far.
@override@JsonKey() final  AppUpdateCheck check;
/// The version whose banner was dismissed in this run.
@override final  String? dismissedVersion;
/// The store page could not be opened: the action reads "Try again"
@override@JsonKey() final  bool storeFailed;
/// "Update" or "Try again"; loading while the store page opens.
@override@JsonKey() final  ButtonStatus updateButton;

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppUpdateStateCopyWith<_AppUpdateState> get copyWith => __$AppUpdateStateCopyWithImpl<_AppUpdateState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppUpdateState&&(identical(other.update, update) || other.update == update)&&(identical(other.check, check) || other.check == check)&&(identical(other.dismissedVersion, dismissedVersion) || other.dismissedVersion == dismissedVersion)&&(identical(other.storeFailed, storeFailed) || other.storeFailed == storeFailed)&&(identical(other.updateButton, updateButton) || other.updateButton == updateButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,update,check,dismissedVersion,storeFailed,updateButton);
}

@override
String toString() {
    return 'AppUpdateState(update: $update, check: $check, dismissedVersion: $dismissedVersion, storeFailed: $storeFailed, updateButton: $updateButton)';
}


}

/// @nodoc
abstract mixin class _$AppUpdateStateCopyWith<$Res> implements $AppUpdateStateCopyWith<$Res> {
  factory _$AppUpdateStateCopyWith(_AppUpdateState value, $Res Function(_AppUpdateState) _then) = __$AppUpdateStateCopyWithImpl;
@override @useResult
$Res call({
 AppUpdate update, AppUpdateCheck check, String? dismissedVersion, bool storeFailed, ButtonStatus updateButton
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
@override @pragma('vm:prefer-inline') $Res call({Object? update = null,Object? check = null,Object? dismissedVersion = freezed,Object? storeFailed = null,Object? updateButton = null,}) {
  return _then(_AppUpdateState(
update: null == update ? _self.update : update // ignore: cast_nullable_to_non_nullable
as AppUpdate,check: null == check ? _self.check : check // ignore: cast_nullable_to_non_nullable
as AppUpdateCheck,dismissedVersion: freezed == dismissedVersion ? _self.dismissedVersion : dismissedVersion // ignore: cast_nullable_to_non_nullable
as String?,storeFailed: null == storeFailed ? _self.storeFailed : storeFailed // ignore: cast_nullable_to_non_nullable
as bool,updateButton: null == updateButton ? _self.updateButton : updateButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,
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
