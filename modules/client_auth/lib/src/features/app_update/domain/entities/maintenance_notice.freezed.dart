// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'maintenance_notice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MaintenanceNotice {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MaintenanceNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MaintenanceNotice()';
}


}

/// @nodoc
class $MaintenanceNoticeCopyWith<$Res>  {
$MaintenanceNoticeCopyWith(MaintenanceNotice _, $Res Function(MaintenanceNotice) __);
}



/// @nodoc


class MaintenanceNoticeNone implements MaintenanceNotice {
  const MaintenanceNoticeNone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MaintenanceNoticeNone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MaintenanceNotice.none()';
}


}




/// @nodoc


class MaintenanceNoticeBanner implements MaintenanceNotice {
  const MaintenanceNoticeBanner(this.window);
  

 final  MaintenanceWindow window;

/// Create a copy of MaintenanceNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MaintenanceNoticeBannerCopyWith<MaintenanceNoticeBanner> get copyWith => _$MaintenanceNoticeBannerCopyWithImpl<MaintenanceNoticeBanner>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MaintenanceNoticeBanner&&(identical(other.window, window) || other.window == window));
}


@override
int get hashCode {
    return Object.hash(runtimeType,window);
}

@override
String toString() {
    return 'MaintenanceNotice.banner(window: $window)';
}


}

/// @nodoc
abstract mixin class $MaintenanceNoticeBannerCopyWith<$Res> implements $MaintenanceNoticeCopyWith<$Res> {
  factory $MaintenanceNoticeBannerCopyWith(MaintenanceNoticeBanner value, $Res Function(MaintenanceNoticeBanner) _then) = _$MaintenanceNoticeBannerCopyWithImpl;
@useResult
$Res call({
 MaintenanceWindow window
});




}
/// @nodoc
class _$MaintenanceNoticeBannerCopyWithImpl<$Res>
    implements $MaintenanceNoticeBannerCopyWith<$Res> {
  _$MaintenanceNoticeBannerCopyWithImpl(this._self, this._then);

  final MaintenanceNoticeBanner _self;
  final $Res Function(MaintenanceNoticeBanner) _then;

/// Create a copy of MaintenanceNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? window = null,}) {
  return _then(MaintenanceNoticeBanner(
null == window ? _self.window : window // ignore: cast_nullable_to_non_nullable
as MaintenanceWindow,
  ));
}


}

// dart format on
