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


class _Retried implements DataExportEvent {
  const _Retried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Retried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DataExportEvent.retried()';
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

 StateStatus get loadStatus;/// Retry after a failed load. While it loads the error stays on screen.
 ButtonStatus get retryButton;/// The last export; null when none was requested.
 DataExport? get export;/// "Request a copy" (or "Request a new copy"): disabled while the
/// cooldown of an expired copy runs.
 ButtonStatus get requestButton;/// "Refresh status" of a preparing export.
 ButtonStatus get refreshButton;/// "Download" of a ready export.
 ButtonStatus get downloadButton;/// The last failed request or download, shown once.
 Failure? get actionFailure; int get failureSerial;
/// Create a copy of DataExportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DataExportStateCopyWith<DataExportState> get copyWith => _$DataExportStateCopyWithImpl<DataExportState>(this as DataExportState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DataExportState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DataExportState&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&(identical(other.retryButton, _this.retryButton) || other.retryButton == _this.retryButton)&&(identical(other.export, _this.export) || other.export == _this.export)&&(identical(other.requestButton, _this.requestButton) || other.requestButton == _this.requestButton)&&(identical(other.refreshButton, _this.refreshButton) || other.refreshButton == _this.refreshButton)&&(identical(other.downloadButton, _this.downloadButton) || other.downloadButton == _this.downloadButton)&&(identical(other.actionFailure, _this.actionFailure) || other.actionFailure == _this.actionFailure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial));
}


@override
int get hashCode {
  final _this = this as DataExportState;
  return Object.hash(runtimeType,_this.loadStatus,_this.retryButton,_this.export,_this.requestButton,_this.refreshButton,_this.downloadButton,_this.actionFailure,_this.failureSerial);
}

@override
String toString() {
  final _this = this as DataExportState;
  return 'DataExportState(loadStatus: ${_this.loadStatus}, retryButton: ${_this.retryButton}, export: ${_this.export}, requestButton: ${_this.requestButton}, refreshButton: ${_this.refreshButton}, downloadButton: ${_this.downloadButton}, actionFailure: ${_this.actionFailure}, failureSerial: ${_this.failureSerial})';
}


}

/// @nodoc
abstract mixin class $DataExportStateCopyWith<$Res>  {
  factory $DataExportStateCopyWith(DataExportState value, $Res Function(DataExportState) _then) = _$DataExportStateCopyWithImpl;
@useResult
$Res call({
 StateStatus loadStatus, ButtonStatus retryButton, DataExport? export, ButtonStatus requestButton, ButtonStatus refreshButton, ButtonStatus downloadButton, Failure? actionFailure, int failureSerial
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
@pragma('vm:prefer-inline') @override $Res call({Object? loadStatus = null,Object? retryButton = null,Object? export = freezed,Object? requestButton = null,Object? refreshButton = null,Object? downloadButton = null,Object? actionFailure = freezed,Object? failureSerial = null,}) {
  return _then(DataExportState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,export: freezed == export ? _self.export : export // ignore: cast_nullable_to_non_nullable
as DataExport?,requestButton: null == requestButton ? _self.requestButton : requestButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,refreshButton: null == refreshButton ? _self.refreshButton : refreshButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,downloadButton: null == downloadButton ? _self.downloadButton : downloadButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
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
  const _DataExportState({this.loadStatus = const StateStatus.initial(), this.retryButton = ButtonStatus.enabled, this.export, this.requestButton = ButtonStatus.enabled, this.refreshButton = ButtonStatus.enabled, this.downloadButton = ButtonStatus.enabled, this.actionFailure, this.failureSerial = 0});
  

@override@JsonKey() final  StateStatus loadStatus;
/// Retry after a failed load. While it loads the error stays on screen.
@override@JsonKey() final  ButtonStatus retryButton;
/// The last export; null when none was requested.
@override final  DataExport? export;
/// "Request a copy" (or "Request a new copy"): disabled while the
/// cooldown of an expired copy runs.
@override@JsonKey() final  ButtonStatus requestButton;
/// "Refresh status" of a preparing export.
@override@JsonKey() final  ButtonStatus refreshButton;
/// "Download" of a ready export.
@override@JsonKey() final  ButtonStatus downloadButton;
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DataExportState&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.retryButton, retryButton) || other.retryButton == retryButton)&&(identical(other.export, export) || other.export == export)&&(identical(other.requestButton, requestButton) || other.requestButton == requestButton)&&(identical(other.refreshButton, refreshButton) || other.refreshButton == refreshButton)&&(identical(other.downloadButton, downloadButton) || other.downloadButton == downloadButton)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loadStatus,retryButton,export,requestButton,refreshButton,downloadButton,actionFailure,failureSerial);
}

@override
String toString() {
    return 'DataExportState(loadStatus: $loadStatus, retryButton: $retryButton, export: $export, requestButton: $requestButton, refreshButton: $refreshButton, downloadButton: $downloadButton, actionFailure: $actionFailure, failureSerial: $failureSerial)';
}


}

/// @nodoc
abstract mixin class _$DataExportStateCopyWith<$Res> implements $DataExportStateCopyWith<$Res> {
  factory _$DataExportStateCopyWith(_DataExportState value, $Res Function(_DataExportState) _then) = __$DataExportStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus loadStatus, ButtonStatus retryButton, DataExport? export, ButtonStatus requestButton, ButtonStatus refreshButton, ButtonStatus downloadButton, Failure? actionFailure, int failureSerial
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
@override @pragma('vm:prefer-inline') $Res call({Object? loadStatus = null,Object? retryButton = null,Object? export = freezed,Object? requestButton = null,Object? refreshButton = null,Object? downloadButton = null,Object? actionFailure = freezed,Object? failureSerial = null,}) {
  return _then(_DataExportState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,export: freezed == export ? _self.export : export // ignore: cast_nullable_to_non_nullable
as DataExport?,requestButton: null == requestButton ? _self.requestButton : requestButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,refreshButton: null == refreshButton ? _self.refreshButton : refreshButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,downloadButton: null == downloadButton ? _self.downloadButton : downloadButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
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
