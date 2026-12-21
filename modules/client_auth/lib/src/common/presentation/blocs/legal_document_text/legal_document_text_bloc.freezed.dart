// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'legal_document_text_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LegalDocumentTextEvent {

 String get documentId; String get languageCode;
/// Create a copy of LegalDocumentTextEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalDocumentTextEventCopyWith<LegalDocumentTextEvent> get copyWith => _$LegalDocumentTextEventCopyWithImpl<LegalDocumentTextEvent>(this as LegalDocumentTextEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LegalDocumentTextEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalDocumentTextEvent&&(identical(other.documentId, _this.documentId) || other.documentId == _this.documentId)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode));
}


@override
int get hashCode {
  final _this = this as LegalDocumentTextEvent;
  return Object.hash(runtimeType,_this.documentId,_this.languageCode);
}

@override
String toString() {
  final _this = this as LegalDocumentTextEvent;
  return 'LegalDocumentTextEvent(documentId: ${_this.documentId}, languageCode: ${_this.languageCode})';
}


}

/// @nodoc
abstract mixin class $LegalDocumentTextEventCopyWith<$Res>  {
  factory $LegalDocumentTextEventCopyWith(LegalDocumentTextEvent value, $Res Function(LegalDocumentTextEvent) _then) = _$LegalDocumentTextEventCopyWithImpl;
@useResult
$Res call({
 String documentId, String languageCode
});




}
/// @nodoc
class _$LegalDocumentTextEventCopyWithImpl<$Res>
    implements $LegalDocumentTextEventCopyWith<$Res> {
  _$LegalDocumentTextEventCopyWithImpl(this._self, this._then);

  final LegalDocumentTextEvent _self;
  final $Res Function(LegalDocumentTextEvent) _then;

/// Create a copy of LegalDocumentTextEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? documentId = null,Object? languageCode = null,}) {
  return _then(LegalDocumentTextEvent.started(
documentId: null == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _Started implements LegalDocumentTextEvent {
  const _Started({required this.documentId, required this.languageCode});
  

@override final  String documentId;
@override final  String languageCode;

/// Create a copy of LegalDocumentTextEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.documentId, documentId) || other.documentId == documentId)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,documentId,languageCode);
}

@override
String toString() {
    return 'LegalDocumentTextEvent.started(documentId: $documentId, languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $LegalDocumentTextEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@override @useResult
$Res call({
 String documentId, String languageCode
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of LegalDocumentTextEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? documentId = null,Object? languageCode = null,}) {
  return _then(_Started(
documentId: null == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$LegalDocumentTextState {

 StateStatus get status;/// The loaded text; null until loaded or when the load failed (the sheet
/// then shows the error of [status]).
 LegalDocumentText? get text;
/// Create a copy of LegalDocumentTextState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalDocumentTextStateCopyWith<LegalDocumentTextState> get copyWith => _$LegalDocumentTextStateCopyWithImpl<LegalDocumentTextState>(this as LegalDocumentTextState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LegalDocumentTextState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalDocumentTextState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.text, _this.text) || other.text == _this.text));
}


@override
int get hashCode {
  final _this = this as LegalDocumentTextState;
  return Object.hash(runtimeType,_this.status,_this.text);
}

@override
String toString() {
  final _this = this as LegalDocumentTextState;
  return 'LegalDocumentTextState(status: ${_this.status}, text: ${_this.text})';
}


}

/// @nodoc
abstract mixin class $LegalDocumentTextStateCopyWith<$Res>  {
  factory $LegalDocumentTextStateCopyWith(LegalDocumentTextState value, $Res Function(LegalDocumentTextState) _then) = _$LegalDocumentTextStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, LegalDocumentText? text
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$LegalDocumentTextStateCopyWithImpl<$Res>
    implements $LegalDocumentTextStateCopyWith<$Res> {
  _$LegalDocumentTextStateCopyWithImpl(this._self, this._then);

  final LegalDocumentTextState _self;
  final $Res Function(LegalDocumentTextState) _then;

/// Create a copy of LegalDocumentTextState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? text = freezed,}) {
  return _then(LegalDocumentTextState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as LegalDocumentText?,
  ));
}
/// Create a copy of LegalDocumentTextState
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


class _LegalDocumentTextState implements LegalDocumentTextState {
  const _LegalDocumentTextState({this.status = const StateStatus.initial(), this.text});
  

@override@JsonKey() final  StateStatus status;
/// The loaded text; null until loaded or when the load failed (the sheet
/// then shows the error of [status]).
@override final  LegalDocumentText? text;

/// Create a copy of LegalDocumentTextState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegalDocumentTextStateCopyWith<_LegalDocumentTextState> get copyWith => __$LegalDocumentTextStateCopyWithImpl<_LegalDocumentTextState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegalDocumentTextState&&(identical(other.status, status) || other.status == status)&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,text);
}

@override
String toString() {
    return 'LegalDocumentTextState(status: $status, text: $text)';
}


}

/// @nodoc
abstract mixin class _$LegalDocumentTextStateCopyWith<$Res> implements $LegalDocumentTextStateCopyWith<$Res> {
  factory _$LegalDocumentTextStateCopyWith(_LegalDocumentTextState value, $Res Function(_LegalDocumentTextState) _then) = __$LegalDocumentTextStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, LegalDocumentText? text
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$LegalDocumentTextStateCopyWithImpl<$Res>
    implements _$LegalDocumentTextStateCopyWith<$Res> {
  __$LegalDocumentTextStateCopyWithImpl(this._self, this._then);

  final _LegalDocumentTextState _self;
  final $Res Function(_LegalDocumentTextState) _then;

/// Create a copy of LegalDocumentTextState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? text = freezed,}) {
  return _then(_LegalDocumentTextState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as LegalDocumentText?,
  ));
}

/// Create a copy of LegalDocumentTextState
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
