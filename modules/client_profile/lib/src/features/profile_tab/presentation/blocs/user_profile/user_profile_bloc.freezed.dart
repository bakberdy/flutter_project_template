// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserProfileEvent implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'UserProfileEvent'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'UserProfileEvent()';
}


}

/// @nodoc
class $UserProfileEventCopyWith<$Res>  {
$UserProfileEventCopyWith(UserProfileEvent _, $Res Function(UserProfileEvent) __);
}



/// @nodoc


class UserProfileStarted with DiagnosticableTreeMixin implements UserProfileEvent {
  const UserProfileStarted();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'UserProfileEvent.started'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'UserProfileEvent.started()';
}


}




/// @nodoc
mixin _$UserProfileState implements DiagnosticableTreeMixin {

 AppInfo? get appInfo; bool get showAppBuildDetails; StateStatus get status;
/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileStateCopyWith<UserProfileState> get copyWith => _$UserProfileStateCopyWithImpl<UserProfileState>(this as UserProfileState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as UserProfileState;
  properties
    ..add(DiagnosticsProperty('type', 'UserProfileState'))
    ..add(DiagnosticsProperty('appInfo', _this.appInfo))..add(DiagnosticsProperty('showAppBuildDetails', _this.showAppBuildDetails))..add(DiagnosticsProperty('status', _this.status));
}

@override
bool operator ==(Object other) {
  final _this = this as UserProfileState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileState&&(identical(other.appInfo, _this.appInfo) || other.appInfo == _this.appInfo)&&(identical(other.showAppBuildDetails, _this.showAppBuildDetails) || other.showAppBuildDetails == _this.showAppBuildDetails)&&(identical(other.status, _this.status) || other.status == _this.status));
}


@override
int get hashCode {
  final _this = this as UserProfileState;
  return Object.hash(runtimeType,_this.appInfo,_this.showAppBuildDetails,_this.status);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as UserProfileState;
  return 'UserProfileState(appInfo: ${_this.appInfo}, showAppBuildDetails: ${_this.showAppBuildDetails}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $UserProfileStateCopyWith<$Res>  {
  factory $UserProfileStateCopyWith(UserProfileState value, $Res Function(UserProfileState) _then) = _$UserProfileStateCopyWithImpl;
@useResult
$Res call({
 AppInfo? appInfo, bool showAppBuildDetails, StateStatus status
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$UserProfileStateCopyWithImpl<$Res>
    implements $UserProfileStateCopyWith<$Res> {
  _$UserProfileStateCopyWithImpl(this._self, this._then);

  final UserProfileState _self;
  final $Res Function(UserProfileState) _then;

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appInfo = freezed,Object? showAppBuildDetails = null,Object? status = null,}) {
  return _then(UserProfileState(
appInfo: freezed == appInfo ? _self.appInfo : appInfo // ignore: cast_nullable_to_non_nullable
as AppInfo?,showAppBuildDetails: null == showAppBuildDetails ? _self.showAppBuildDetails : showAppBuildDetails // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,
  ));
}
/// Create a copy of UserProfileState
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


class _UserProfileState with DiagnosticableTreeMixin implements UserProfileState {
  const _UserProfileState({this.appInfo, this.showAppBuildDetails = false, this.status = const StateStatus.initial()});
  

@override final  AppInfo? appInfo;
@override@JsonKey() final  bool showAppBuildDetails;
@override@JsonKey() final  StateStatus status;

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileStateCopyWith<_UserProfileState> get copyWith => __$UserProfileStateCopyWithImpl<_UserProfileState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'UserProfileState'))
    ..add(DiagnosticsProperty('appInfo', appInfo))..add(DiagnosticsProperty('showAppBuildDetails', showAppBuildDetails))..add(DiagnosticsProperty('status', status));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfileState&&(identical(other.appInfo, appInfo) || other.appInfo == appInfo)&&(identical(other.showAppBuildDetails, showAppBuildDetails) || other.showAppBuildDetails == showAppBuildDetails)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appInfo,showAppBuildDetails,status);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'UserProfileState(appInfo: $appInfo, showAppBuildDetails: $showAppBuildDetails, status: $status)';
}


}

/// @nodoc
abstract mixin class _$UserProfileStateCopyWith<$Res> implements $UserProfileStateCopyWith<$Res> {
  factory _$UserProfileStateCopyWith(_UserProfileState value, $Res Function(_UserProfileState) _then) = __$UserProfileStateCopyWithImpl;
@override @useResult
$Res call({
 AppInfo? appInfo, bool showAppBuildDetails, StateStatus status
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$UserProfileStateCopyWithImpl<$Res>
    implements _$UserProfileStateCopyWith<$Res> {
  __$UserProfileStateCopyWithImpl(this._self, this._then);

  final _UserProfileState _self;
  final $Res Function(_UserProfileState) _then;

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appInfo = freezed,Object? showAppBuildDetails = null,Object? status = null,}) {
  return _then(_UserProfileState(
appInfo: freezed == appInfo ? _self.appInfo : appInfo // ignore: cast_nullable_to_non_nullable
as AppInfo?,showAppBuildDetails: null == showAppBuildDetails ? _self.showAppBuildDetails : showAppBuildDetails // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,
  ));
}

/// Create a copy of UserProfileState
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
