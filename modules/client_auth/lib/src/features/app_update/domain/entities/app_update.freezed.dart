// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_update.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppUpdate {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdate);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdate()';
}


}

/// @nodoc
class $AppUpdateCopyWith<$Res>  {
$AppUpdateCopyWith(AppUpdate _, $Res Function(AppUpdate) __);
}



/// @nodoc


class AppUpdateNone implements AppUpdate {
  const AppUpdateNone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateNone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdate.none()';
}


}




/// @nodoc


class AppUpdateOptional implements AppUpdate {
  const AppUpdateOptional({required this.latestVersion, required this.storeUrl});
  

 final  String latestVersion;
 final  String? storeUrl;

/// Create a copy of AppUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUpdateOptionalCopyWith<AppUpdateOptional> get copyWith => _$AppUpdateOptionalCopyWithImpl<AppUpdateOptional>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateOptional&&(identical(other.latestVersion, latestVersion) || other.latestVersion == latestVersion)&&(identical(other.storeUrl, storeUrl) || other.storeUrl == storeUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,latestVersion,storeUrl);
}

@override
String toString() {
    return 'AppUpdate.optional(latestVersion: $latestVersion, storeUrl: $storeUrl)';
}


}

/// @nodoc
abstract mixin class $AppUpdateOptionalCopyWith<$Res> implements $AppUpdateCopyWith<$Res> {
  factory $AppUpdateOptionalCopyWith(AppUpdateOptional value, $Res Function(AppUpdateOptional) _then) = _$AppUpdateOptionalCopyWithImpl;
@useResult
$Res call({
 String latestVersion, String? storeUrl
});




}
/// @nodoc
class _$AppUpdateOptionalCopyWithImpl<$Res>
    implements $AppUpdateOptionalCopyWith<$Res> {
  _$AppUpdateOptionalCopyWithImpl(this._self, this._then);

  final AppUpdateOptional _self;
  final $Res Function(AppUpdateOptional) _then;

/// Create a copy of AppUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? latestVersion = null,Object? storeUrl = freezed,}) {
  return _then(AppUpdateOptional(
latestVersion: null == latestVersion ? _self.latestVersion : latestVersion // ignore: cast_nullable_to_non_nullable
as String,storeUrl: freezed == storeUrl ? _self.storeUrl : storeUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class AppUpdateMandatory implements AppUpdate {
  const AppUpdateMandatory({required this.storeUrl});
  

 final  String? storeUrl;

/// Create a copy of AppUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUpdateMandatoryCopyWith<AppUpdateMandatory> get copyWith => _$AppUpdateMandatoryCopyWithImpl<AppUpdateMandatory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateMandatory&&(identical(other.storeUrl, storeUrl) || other.storeUrl == storeUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,storeUrl);
}

@override
String toString() {
    return 'AppUpdate.mandatory(storeUrl: $storeUrl)';
}


}

/// @nodoc
abstract mixin class $AppUpdateMandatoryCopyWith<$Res> implements $AppUpdateCopyWith<$Res> {
  factory $AppUpdateMandatoryCopyWith(AppUpdateMandatory value, $Res Function(AppUpdateMandatory) _then) = _$AppUpdateMandatoryCopyWithImpl;
@useResult
$Res call({
 String? storeUrl
});




}
/// @nodoc
class _$AppUpdateMandatoryCopyWithImpl<$Res>
    implements $AppUpdateMandatoryCopyWith<$Res> {
  _$AppUpdateMandatoryCopyWithImpl(this._self, this._then);

  final AppUpdateMandatory _self;
  final $Res Function(AppUpdateMandatory) _then;

/// Create a copy of AppUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? storeUrl = freezed,}) {
  return _then(AppUpdateMandatory(
storeUrl: freezed == storeUrl ? _self.storeUrl : storeUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
