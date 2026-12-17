// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'legal_documents_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LegalDocumentsEvent {

 String get languageCode;
/// Create a copy of LegalDocumentsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalDocumentsEventCopyWith<LegalDocumentsEvent> get copyWith => _$LegalDocumentsEventCopyWithImpl<LegalDocumentsEvent>(this as LegalDocumentsEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LegalDocumentsEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalDocumentsEvent&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode));
}


@override
int get hashCode {
  final _this = this as LegalDocumentsEvent;
  return Object.hash(runtimeType,_this.languageCode);
}

@override
String toString() {
  final _this = this as LegalDocumentsEvent;
  return 'LegalDocumentsEvent(languageCode: ${_this.languageCode})';
}


}

/// @nodoc
abstract mixin class $LegalDocumentsEventCopyWith<$Res>  {
  factory $LegalDocumentsEventCopyWith(LegalDocumentsEvent value, $Res Function(LegalDocumentsEvent) _then) = _$LegalDocumentsEventCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class _$LegalDocumentsEventCopyWithImpl<$Res>
    implements $LegalDocumentsEventCopyWith<$Res> {
  _$LegalDocumentsEventCopyWithImpl(this._self, this._then);

  final LegalDocumentsEvent _self;
  final $Res Function(LegalDocumentsEvent) _then;

/// Create a copy of LegalDocumentsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? languageCode = null,}) {
  return _then(LegalDocumentsEvent.started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _Started implements LegalDocumentsEvent {
  const _Started({required this.languageCode});
  

@override final  String languageCode;

/// Create a copy of LegalDocumentsEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'LegalDocumentsEvent.started(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $LegalDocumentsEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@override @useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of LegalDocumentsEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_Started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$LegalDocumentsState {

 StateStatus get status;/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
 Failure? get failure;/// The documents shown; null until loaded.
 LegalDocumentsList? get list;
/// Create a copy of LegalDocumentsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalDocumentsStateCopyWith<LegalDocumentsState> get copyWith => _$LegalDocumentsStateCopyWithImpl<LegalDocumentsState>(this as LegalDocumentsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LegalDocumentsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalDocumentsState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.list, _this.list) || other.list == _this.list));
}


@override
int get hashCode {
  final _this = this as LegalDocumentsState;
  return Object.hash(runtimeType,_this.status,_this.failure,_this.list);
}

@override
String toString() {
  final _this = this as LegalDocumentsState;
  return 'LegalDocumentsState(status: ${_this.status}, failure: ${_this.failure}, list: ${_this.list})';
}


}

/// @nodoc
abstract mixin class $LegalDocumentsStateCopyWith<$Res>  {
  factory $LegalDocumentsStateCopyWith(LegalDocumentsState value, $Res Function(LegalDocumentsState) _then) = _$LegalDocumentsStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, Failure? failure, LegalDocumentsList? list
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$LegalDocumentsStateCopyWithImpl<$Res>
    implements $LegalDocumentsStateCopyWith<$Res> {
  _$LegalDocumentsStateCopyWithImpl(this._self, this._then);

  final LegalDocumentsState _self;
  final $Res Function(LegalDocumentsState) _then;

/// Create a copy of LegalDocumentsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? failure = freezed,Object? list = freezed,}) {
  return _then(LegalDocumentsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,list: freezed == list ? _self.list : list // ignore: cast_nullable_to_non_nullable
as LegalDocumentsList?,
  ));
}
/// Create a copy of LegalDocumentsState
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


class _LegalDocumentsState implements LegalDocumentsState {
  const _LegalDocumentsState({this.status = const StateStatus.initial(), this.failure, this.list});
  

@override@JsonKey() final  StateStatus status;
/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
@override final  Failure? failure;
/// The documents shown; null until loaded.
@override final  LegalDocumentsList? list;

/// Create a copy of LegalDocumentsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegalDocumentsStateCopyWith<_LegalDocumentsState> get copyWith => __$LegalDocumentsStateCopyWithImpl<_LegalDocumentsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegalDocumentsState&&(identical(other.status, status) || other.status == status)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.list, list) || other.list == list));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,failure,list);
}

@override
String toString() {
    return 'LegalDocumentsState(status: $status, failure: $failure, list: $list)';
}


}

/// @nodoc
abstract mixin class _$LegalDocumentsStateCopyWith<$Res> implements $LegalDocumentsStateCopyWith<$Res> {
  factory _$LegalDocumentsStateCopyWith(_LegalDocumentsState value, $Res Function(_LegalDocumentsState) _then) = __$LegalDocumentsStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, Failure? failure, LegalDocumentsList? list
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$LegalDocumentsStateCopyWithImpl<$Res>
    implements _$LegalDocumentsStateCopyWith<$Res> {
  __$LegalDocumentsStateCopyWithImpl(this._self, this._then);

  final _LegalDocumentsState _self;
  final $Res Function(_LegalDocumentsState) _then;

/// Create a copy of LegalDocumentsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? failure = freezed,Object? list = freezed,}) {
  return _then(_LegalDocumentsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,list: freezed == list ? _self.list : list // ignore: cast_nullable_to_non_nullable
as LegalDocumentsList?,
  ));
}

/// Create a copy of LegalDocumentsState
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
