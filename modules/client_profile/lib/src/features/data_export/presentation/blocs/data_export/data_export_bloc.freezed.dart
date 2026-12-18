// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'data_export_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DataExportEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DataExportEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DataExportEvent()';
}


}

/// @nodoc
class $DataExportEventCopyWith<$Res>  {
$DataExportEventCopyWith(DataExportEvent _, $Res Function(DataExportEvent) __);
}



/// @nodoc


class _Started implements DataExportEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DataExportEvent.started()';
}


}




/// @nodoc


class _Refreshed implements DataExportEvent {
  const _Refreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Refreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DataExportEvent.refreshed()';
}


}




/// @nodoc


class _Requested implements DataExportEvent {
  const _Requested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Requested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DataExportEvent.requested()';
}


}




/// @nodoc


class _DownloadRequested implements DataExportEvent {
  const _DownloadRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DownloadRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DataExportEvent.downloadRequested()';
}


}




/// @nodoc
mixin _$DataExportState {

 StateStatus get loadStatus;/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
 Failure? get loadFailure;/// The last export; null when none was requested.
 DataExport? get export;/// Request or download is running: both buttons are inert.
 bool get working;/// The last failed request or download, shown once.
 Failure? get actionFailure; int get failureSerial;
/// Create a copy of DataExportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DataExportStateCopyWith<DataExportState> get copyWith => _$DataExportStateCopyWithImpl<DataExportState>(this as DataExportState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DataExportState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DataExportState&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.export, _this.export) || other.export == _this.export)&&(identical(other.working, _this.working) || other.working == _this.working)&&(identical(other.actionFailure, _this.actionFailure) || other.actionFailure == _this.actionFailure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial));
}


@override
int get hashCode {
  final _this = this as DataExportState;
  return Object.hash(runtimeType,_this.loadStatus,_this.loadFailure,_this.export,_this.working,_this.actionFailure,_this.failureSerial);
}

@override
String toString() {
  final _this = this as DataExportState;
  return 'DataExportState(loadStatus: ${_this.loadStatus}, loadFailure: ${_this.loadFailure}, export: ${_this.export}, working: ${_this.working}, actionFailure: ${_this.actionFailure}, failureSerial: ${_this.failureSerial})';
}


}

/// @nodoc
abstract mixin class $DataExportStateCopyWith<$Res>  {
  factory $DataExportStateCopyWith(DataExportState value, $Res Function(DataExportState) _then) = _$DataExportStateCopyWithImpl;
@useResult
$Res call({
 StateStatus loadStatus, Failure? loadFailure, DataExport? export, bool working, Failure? actionFailure, int failureSerial
});


$StateStatusCopyWith<$Res> get loadStatus;

}
/// @nodoc
class _$DataExportStateCopyWithImpl<$Res>
    implements $DataExportStateCopyWith<$Res> {
  _$DataExportStateCopyWithImpl(this._self, this._then);

  final DataExportState _self;
  final $Res Function(DataExportState) _then;

/// Create a copy of DataExportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loadStatus = null,Object? loadFailure = freezed,Object? export = freezed,Object? working = null,Object? actionFailure = freezed,Object? failureSerial = null,}) {
  return _then(DataExportState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,export: freezed == export ? _self.export : export // ignore: cast_nullable_to_non_nullable
as DataExport?,working: null == working ? _self.working : working // ignore: cast_nullable_to_non_nullable
as bool,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of DataExportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}
}



/// @nodoc


class _DataExportState implements DataExportState {
  const _DataExportState({this.loadStatus = const StateStatus.initial(), this.loadFailure, this.export, this.working = false, this.actionFailure, this.failureSerial = 0});
  

@override@JsonKey() final  StateStatus loadStatus;
/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
@override final  Failure? loadFailure;
/// The last export; null when none was requested.
@override final  DataExport? export;
/// Request or download is running: both buttons are inert.
@override@JsonKey() final  bool working;
/// The last failed request or download, shown once.
@override final  Failure? actionFailure;
@override@JsonKey() final  int failureSerial;

/// Create a copy of DataExportState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DataExportStateCopyWith<_DataExportState> get copyWith => __$DataExportStateCopyWithImpl<_DataExportState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DataExportState&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.export, export) || other.export == export)&&(identical(other.working, working) || other.working == working)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loadStatus,loadFailure,export,working,actionFailure,failureSerial);
}

@override
String toString() {
    return 'DataExportState(loadStatus: $loadStatus, loadFailure: $loadFailure, export: $export, working: $working, actionFailure: $actionFailure, failureSerial: $failureSerial)';
}


}

/// @nodoc
abstract mixin class _$DataExportStateCopyWith<$Res> implements $DataExportStateCopyWith<$Res> {
  factory _$DataExportStateCopyWith(_DataExportState value, $Res Function(_DataExportState) _then) = __$DataExportStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus loadStatus, Failure? loadFailure, DataExport? export, bool working, Failure? actionFailure, int failureSerial
});


@override $StateStatusCopyWith<$Res> get loadStatus;

}
/// @nodoc
class __$DataExportStateCopyWithImpl<$Res>
    implements _$DataExportStateCopyWith<$Res> {
  __$DataExportStateCopyWithImpl(this._self, this._then);

  final _DataExportState _self;
  final $Res Function(_DataExportState) _then;

/// Create a copy of DataExportState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loadStatus = null,Object? loadFailure = freezed,Object? export = freezed,Object? working = null,Object? actionFailure = freezed,Object? failureSerial = null,}) {
  return _then(_DataExportState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,export: freezed == export ? _self.export : export // ignore: cast_nullable_to_non_nullable
as DataExport?,working: null == working ? _self.working : working // ignore: cast_nullable_to_non_nullable
as bool,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of DataExportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}
}

// dart format on
