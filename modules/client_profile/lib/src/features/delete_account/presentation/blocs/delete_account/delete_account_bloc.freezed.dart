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

 StateStatus get previewStatus;/// The consequences; null until loaded.
 DeletionPreview? get preview;/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
 Failure? get previewFailure;/// The deletion request.
 StateStatus get requestStatus;/// Set once the deletion is requested: the latest date of erasure.
 DeletionRequested? get requested;
/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteAccountStateCopyWith<DeleteAccountState> get copyWith => _$DeleteAccountStateCopyWithImpl<DeleteAccountState>(this as DeleteAccountState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeleteAccountState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountState&&(identical(other.previewStatus, _this.previewStatus) || other.previewStatus == _this.previewStatus)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.previewFailure, _this.previewFailure) || other.previewFailure == _this.previewFailure)&&(identical(other.requestStatus, _this.requestStatus) || other.requestStatus == _this.requestStatus)&&(identical(other.requested, _this.requested) || other.requested == _this.requested));
}


@override
int get hashCode {
  final _this = this as DeleteAccountState;
  return Object.hash(runtimeType,_this.previewStatus,_this.preview,_this.previewFailure,_this.requestStatus,_this.requested);
}

@override
String toString() {
  final _this = this as DeleteAccountState;
  return 'DeleteAccountState(previewStatus: ${_this.previewStatus}, preview: ${_this.preview}, previewFailure: ${_this.previewFailure}, requestStatus: ${_this.requestStatus}, requested: ${_this.requested})';
}


}

/// @nodoc
abstract mixin class $DeleteAccountStateCopyWith<$Res>  {
  factory $DeleteAccountStateCopyWith(DeleteAccountState value, $Res Function(DeleteAccountState) _then) = _$DeleteAccountStateCopyWithImpl;
@useResult
$Res call({
 StateStatus previewStatus, DeletionPreview? preview, Failure? previewFailure, StateStatus requestStatus, DeletionRequested? requested
});


$StateStatusCopyWith<$Res> get previewStatus;$StateStatusCopyWith<$Res> get requestStatus;

}
/// @nodoc
class _$DeleteAccountStateCopyWithImpl<$Res>
    implements $DeleteAccountStateCopyWith<$Res> {
  _$DeleteAccountStateCopyWithImpl(this._self, this._then);

  final DeleteAccountState _self;
  final $Res Function(DeleteAccountState) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? previewStatus = null,Object? preview = freezed,Object? previewFailure = freezed,Object? requestStatus = null,Object? requested = freezed,}) {
  return _then(DeleteAccountState(
previewStatus: null == previewStatus ? _self.previewStatus : previewStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as DeletionPreview?,previewFailure: freezed == previewFailure ? _self.previewFailure : previewFailure // ignore: cast_nullable_to_non_nullable
as Failure?,requestStatus: null == requestStatus ? _self.requestStatus : requestStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,requested: freezed == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as DeletionRequested?,
  ));
}
/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get previewStatus {
  
  return $StateStatusCopyWith<$Res>(_self.previewStatus, (value) {
    return _then(_self.copyWith(previewStatus: value));
  });
}/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get requestStatus {
  
  return $StateStatusCopyWith<$Res>(_self.requestStatus, (value) {
    return _then(_self.copyWith(requestStatus: value));
  });
}
}



/// @nodoc


class _DeleteAccountState implements DeleteAccountState {
  const _DeleteAccountState({this.previewStatus = const StateStatus.initial(), this.preview, this.previewFailure, this.requestStatus = const StateStatus.initial(), this.requested});
  

@override@JsonKey() final  StateStatus previewStatus;
/// The consequences; null until loaded.
@override final  DeletionPreview? preview;
/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
@override final  Failure? previewFailure;
/// The deletion request.
@override@JsonKey() final  StateStatus requestStatus;
/// Set once the deletion is requested: the latest date of erasure.
@override final  DeletionRequested? requested;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeleteAccountStateCopyWith<_DeleteAccountState> get copyWith => __$DeleteAccountStateCopyWithImpl<_DeleteAccountState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeleteAccountState&&(identical(other.previewStatus, previewStatus) || other.previewStatus == previewStatus)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.previewFailure, previewFailure) || other.previewFailure == previewFailure)&&(identical(other.requestStatus, requestStatus) || other.requestStatus == requestStatus)&&(identical(other.requested, requested) || other.requested == requested));
}


@override
int get hashCode {
    return Object.hash(runtimeType,previewStatus,preview,previewFailure,requestStatus,requested);
}

@override
String toString() {
    return 'DeleteAccountState(previewStatus: $previewStatus, preview: $preview, previewFailure: $previewFailure, requestStatus: $requestStatus, requested: $requested)';
}


}

/// @nodoc
abstract mixin class _$DeleteAccountStateCopyWith<$Res> implements $DeleteAccountStateCopyWith<$Res> {
  factory _$DeleteAccountStateCopyWith(_DeleteAccountState value, $Res Function(_DeleteAccountState) _then) = __$DeleteAccountStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus previewStatus, DeletionPreview? preview, Failure? previewFailure, StateStatus requestStatus, DeletionRequested? requested
});


@override $StateStatusCopyWith<$Res> get previewStatus;@override $StateStatusCopyWith<$Res> get requestStatus;

}
/// @nodoc
class __$DeleteAccountStateCopyWithImpl<$Res>
    implements _$DeleteAccountStateCopyWith<$Res> {
  __$DeleteAccountStateCopyWithImpl(this._self, this._then);

  final _DeleteAccountState _self;
  final $Res Function(_DeleteAccountState) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? previewStatus = null,Object? preview = freezed,Object? previewFailure = freezed,Object? requestStatus = null,Object? requested = freezed,}) {
  return _then(_DeleteAccountState(
previewStatus: null == previewStatus ? _self.previewStatus : previewStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as DeletionPreview?,previewFailure: freezed == previewFailure ? _self.previewFailure : previewFailure // ignore: cast_nullable_to_non_nullable
as Failure?,requestStatus: null == requestStatus ? _self.requestStatus : requestStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,requested: freezed == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as DeletionRequested?,
  ));
}

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get previewStatus {
  
  return $StateStatusCopyWith<$Res>(_self.previewStatus, (value) {
    return _then(_self.copyWith(previewStatus: value));
  });
}/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get requestStatus {
  
  return $StateStatusCopyWith<$Res>(_self.requestStatus, (value) {
    return _then(_self.copyWith(requestStatus: value));
  });
}
}

// dart format on
