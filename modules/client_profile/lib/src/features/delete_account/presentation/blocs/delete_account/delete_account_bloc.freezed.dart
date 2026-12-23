// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_account_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeleteAccountEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountEvent()';
}


}

/// @nodoc
class $DeleteAccountEventCopyWith<$Res>  {
$DeleteAccountEventCopyWith(DeleteAccountEvent _, $Res Function(DeleteAccountEvent) __);
}



/// @nodoc


class _Started implements DeleteAccountEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountEvent.started()';
}


}




/// @nodoc


class _Retried implements DeleteAccountEvent {
  const _Retried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Retried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountEvent.retried()';
}


}




/// @nodoc


class _Confirmed implements DeleteAccountEvent {
  const _Confirmed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Confirmed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountEvent.confirmed()';
}


}




/// @nodoc
mixin _$DeleteAccountState {

/// Why the account is deleted (`consentWithdrawn` records the withdrawal
/// of consent).
 DeletionReason get reason;/// The screen: loading the consequences, or the last failure of the
/// load or of the request.
 StateStatus get status;/// The consequences; null until loaded.
 DeletionPreview? get preview;/// Retry after a failed load. While it loads the error stays on screen.
 ButtonStatus get retryButton;/// "Delete" in the confirmation: enabled once the consequences are
/// loaded, loading while the request runs, disabled once it went through.
 ButtonStatus get deleteButton;/// The cancel button of the confirmation sheet: disabled while the
/// deletion is requested.
 ButtonStatus get cancelButton;/// Set once the deletion is requested: the latest date of erasure.
 DeletionRequested? get requested;
/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteAccountStateCopyWith<DeleteAccountState> get copyWith => _$DeleteAccountStateCopyWithImpl<DeleteAccountState>(this as DeleteAccountState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeleteAccountState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountState&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.retryButton, _this.retryButton) || other.retryButton == _this.retryButton)&&(identical(other.deleteButton, _this.deleteButton) || other.deleteButton == _this.deleteButton)&&(identical(other.cancelButton, _this.cancelButton) || other.cancelButton == _this.cancelButton)&&(identical(other.requested, _this.requested) || other.requested == _this.requested));
}


@override
int get hashCode {
  final _this = this as DeleteAccountState;
  return Object.hash(runtimeType,_this.reason,_this.status,_this.preview,_this.retryButton,_this.deleteButton,_this.cancelButton,_this.requested);
}

@override
String toString() {
  final _this = this as DeleteAccountState;
  return 'DeleteAccountState(reason: ${_this.reason}, status: ${_this.status}, preview: ${_this.preview}, retryButton: ${_this.retryButton}, deleteButton: ${_this.deleteButton}, cancelButton: ${_this.cancelButton}, requested: ${_this.requested})';
}


}

/// @nodoc
abstract mixin class $DeleteAccountStateCopyWith<$Res>  {
  factory $DeleteAccountStateCopyWith(DeleteAccountState value, $Res Function(DeleteAccountState) _then) = _$DeleteAccountStateCopyWithImpl;
@useResult
$Res call({
 DeletionReason reason, StateStatus status, DeletionPreview? preview, ButtonStatus retryButton, ButtonStatus deleteButton, ButtonStatus cancelButton, DeletionRequested? requested
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$DeleteAccountStateCopyWithImpl<$Res>
    implements $DeleteAccountStateCopyWith<$Res> {
  _$DeleteAccountStateCopyWithImpl(this._self, this._then);

  final DeleteAccountState _self;
  final $Res Function(DeleteAccountState) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = null,Object? status = null,Object? preview = freezed,Object? retryButton = null,Object? deleteButton = null,Object? cancelButton = null,Object? requested = freezed,}) {
  return _then(DeleteAccountState(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as DeletionReason,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as DeletionPreview?,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,deleteButton: null == deleteButton ? _self.deleteButton : deleteButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,cancelButton: null == cancelButton ? _self.cancelButton : cancelButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,requested: freezed == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as DeletionRequested?,
  ));
}
/// Create a copy of DeleteAccountState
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


class _DeleteAccountState implements DeleteAccountState {
  const _DeleteAccountState({required this.reason, this.status = const StateStatus.initial(), this.preview, this.retryButton = ButtonStatus.enabled, this.deleteButton = ButtonStatus.disabled, this.cancelButton = ButtonStatus.enabled, this.requested});
  

/// Why the account is deleted (`consentWithdrawn` records the withdrawal
/// of consent).
@override final  DeletionReason reason;
/// The screen: loading the consequences, or the last failure of the
/// load or of the request.
@override@JsonKey() final  StateStatus status;
/// The consequences; null until loaded.
@override final  DeletionPreview? preview;
/// Retry after a failed load. While it loads the error stays on screen.
@override@JsonKey() final  ButtonStatus retryButton;
/// "Delete" in the confirmation: enabled once the consequences are
/// loaded, loading while the request runs, disabled once it went through.
@override@JsonKey() final  ButtonStatus deleteButton;
/// The cancel button of the confirmation sheet: disabled while the
/// deletion is requested.
@override@JsonKey() final  ButtonStatus cancelButton;
/// Set once the deletion is requested: the latest date of erasure.
@override final  DeletionRequested? requested;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeleteAccountStateCopyWith<_DeleteAccountState> get copyWith => __$DeleteAccountStateCopyWithImpl<_DeleteAccountState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeleteAccountState&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.status, status) || other.status == status)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.retryButton, retryButton) || other.retryButton == retryButton)&&(identical(other.deleteButton, deleteButton) || other.deleteButton == deleteButton)&&(identical(other.cancelButton, cancelButton) || other.cancelButton == cancelButton)&&(identical(other.requested, requested) || other.requested == requested));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,status,preview,retryButton,deleteButton,cancelButton,requested);
}

@override
String toString() {
    return 'DeleteAccountState(reason: $reason, status: $status, preview: $preview, retryButton: $retryButton, deleteButton: $deleteButton, cancelButton: $cancelButton, requested: $requested)';
}


}

/// @nodoc
abstract mixin class _$DeleteAccountStateCopyWith<$Res> implements $DeleteAccountStateCopyWith<$Res> {
  factory _$DeleteAccountStateCopyWith(_DeleteAccountState value, $Res Function(_DeleteAccountState) _then) = __$DeleteAccountStateCopyWithImpl;
@override @useResult
$Res call({
 DeletionReason reason, StateStatus status, DeletionPreview? preview, ButtonStatus retryButton, ButtonStatus deleteButton, ButtonStatus cancelButton, DeletionRequested? requested
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$DeleteAccountStateCopyWithImpl<$Res>
    implements _$DeleteAccountStateCopyWith<$Res> {
  __$DeleteAccountStateCopyWithImpl(this._self, this._then);

  final _DeleteAccountState _self;
  final $Res Function(_DeleteAccountState) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? status = null,Object? preview = freezed,Object? retryButton = null,Object? deleteButton = null,Object? cancelButton = null,Object? requested = freezed,}) {
  return _then(_DeleteAccountState(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as DeletionReason,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as DeletionPreview?,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,deleteButton: null == deleteButton ? _self.deleteButton : deleteButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,cancelButton: null == cancelButton ? _self.cancelButton : cancelButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,requested: freezed == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as DeletionRequested?,
  ));
}

/// Create a copy of DeleteAccountState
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
