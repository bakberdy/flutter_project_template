// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'legal_document_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LegalDocumentEvent {

 String get languageCode;
/// Create a copy of LegalDocumentEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalDocumentEventCopyWith<LegalDocumentEvent> get copyWith => _$LegalDocumentEventCopyWithImpl<LegalDocumentEvent>(this as LegalDocumentEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LegalDocumentEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalDocumentEvent&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode));
}


@override
int get hashCode {
  final _this = this as LegalDocumentEvent;
  return Object.hash(runtimeType,_this.languageCode);
}

@override
String toString() {
  final _this = this as LegalDocumentEvent;
  return 'LegalDocumentEvent(languageCode: ${_this.languageCode})';
}


}

/// @nodoc
abstract mixin class $LegalDocumentEventCopyWith<$Res>  {
  factory $LegalDocumentEventCopyWith(LegalDocumentEvent value, $Res Function(LegalDocumentEvent) _then) = _$LegalDocumentEventCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class _$LegalDocumentEventCopyWithImpl<$Res>
    implements $LegalDocumentEventCopyWith<$Res> {
  _$LegalDocumentEventCopyWithImpl(this._self, this._then);

  final LegalDocumentEvent _self;
  final $Res Function(LegalDocumentEvent) _then;

/// Create a copy of LegalDocumentEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? languageCode = null,}) {
  return _then(_self.copyWith(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _Started implements LegalDocumentEvent {
  const _Started({required this.code, required this.languageCode});
  

 final  String code;
@override final  String languageCode;

/// Create a copy of LegalDocumentEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.code, code) || other.code == code)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,languageCode);
}

@override
String toString() {
    return 'LegalDocumentEvent.started(code: $code, languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $LegalDocumentEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@override @useResult
$Res call({
 String code, String languageCode
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of LegalDocumentEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? languageCode = null,}) {
  return _then(_Started(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _Retried implements LegalDocumentEvent {
  const _Retried({required this.code, required this.languageCode});
  

 final  String code;
@override final  String languageCode;

/// Create a copy of LegalDocumentEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RetriedCopyWith<_Retried> get copyWith => __$RetriedCopyWithImpl<_Retried>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Retried&&(identical(other.code, code) || other.code == code)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,languageCode);
}

@override
String toString() {
    return 'LegalDocumentEvent.retried(code: $code, languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$RetriedCopyWith<$Res> implements $LegalDocumentEventCopyWith<$Res> {
  factory _$RetriedCopyWith(_Retried value, $Res Function(_Retried) _then) = __$RetriedCopyWithImpl;
@override @useResult
$Res call({
 String code, String languageCode
});




}
/// @nodoc
class __$RetriedCopyWithImpl<$Res>
    implements _$RetriedCopyWith<$Res> {
  __$RetriedCopyWithImpl(this._self, this._then);

  final _Retried _self;
  final $Res Function(_Retried) _then;

/// Create a copy of LegalDocumentEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? languageCode = null,}) {
  return _then(_Retried(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _LanguageSelected implements LegalDocumentEvent {
  const _LanguageSelected(this.languageCode);
  

@override final  String languageCode;

/// Create a copy of LegalDocumentEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LanguageSelectedCopyWith<_LanguageSelected> get copyWith => __$LanguageSelectedCopyWithImpl<_LanguageSelected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LanguageSelected&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'LegalDocumentEvent.languageSelected(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$LanguageSelectedCopyWith<$Res> implements $LegalDocumentEventCopyWith<$Res> {
  factory _$LanguageSelectedCopyWith(_LanguageSelected value, $Res Function(_LanguageSelected) _then) = __$LanguageSelectedCopyWithImpl;
@override @useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$LanguageSelectedCopyWithImpl<$Res>
    implements _$LanguageSelectedCopyWith<$Res> {
  __$LanguageSelectedCopyWithImpl(this._self, this._then);

  final _LanguageSelected _self;
  final $Res Function(_LanguageSelected) _then;

/// Create a copy of LegalDocumentEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_LanguageSelected(
null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$LegalDocumentState {

 StateStatus get status;/// Retry after the first load failed. While it loads the error stays on
/// screen.
 ButtonStatus get retryButton;/// The document shown; null until loaded.
 LegalDocumentDetails? get details;/// The language being loaded after the reader picked it.
 String? get loadingLanguage;/// The language whose chip is selected: the one being loaded, else the
/// one of the document shown.
 String? get selectedLanguage;/// The last failed change of the language: the document shown stays.
/// [failureSerial] tells a new failure from the same one.
 Failure? get languageFailure; int get failureSerial;
/// Create a copy of LegalDocumentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalDocumentStateCopyWith<LegalDocumentState> get copyWith => _$LegalDocumentStateCopyWithImpl<LegalDocumentState>(this as LegalDocumentState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LegalDocumentState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalDocumentState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.retryButton, _this.retryButton) || other.retryButton == _this.retryButton)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.loadingLanguage, _this.loadingLanguage) || other.loadingLanguage == _this.loadingLanguage)&&(identical(other.selectedLanguage, _this.selectedLanguage) || other.selectedLanguage == _this.selectedLanguage)&&(identical(other.languageFailure, _this.languageFailure) || other.languageFailure == _this.languageFailure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial));
}


@override
int get hashCode {
  final _this = this as LegalDocumentState;
  return Object.hash(runtimeType,_this.status,_this.retryButton,_this.details,_this.loadingLanguage,_this.selectedLanguage,_this.languageFailure,_this.failureSerial);
}

@override
String toString() {
  final _this = this as LegalDocumentState;
  return 'LegalDocumentState(status: ${_this.status}, retryButton: ${_this.retryButton}, details: ${_this.details}, loadingLanguage: ${_this.loadingLanguage}, selectedLanguage: ${_this.selectedLanguage}, languageFailure: ${_this.languageFailure}, failureSerial: ${_this.failureSerial})';
}


}

/// @nodoc
abstract mixin class $LegalDocumentStateCopyWith<$Res>  {
  factory $LegalDocumentStateCopyWith(LegalDocumentState value, $Res Function(LegalDocumentState) _then) = _$LegalDocumentStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, ButtonStatus retryButton, LegalDocumentDetails? details, String? loadingLanguage, String? selectedLanguage, Failure? languageFailure, int failureSerial
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$LegalDocumentStateCopyWithImpl<$Res>
    implements $LegalDocumentStateCopyWith<$Res> {
  _$LegalDocumentStateCopyWithImpl(this._self, this._then);

  final LegalDocumentState _self;
  final $Res Function(LegalDocumentState) _then;

/// Create a copy of LegalDocumentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? retryButton = null,Object? details = freezed,Object? loadingLanguage = freezed,Object? selectedLanguage = freezed,Object? languageFailure = freezed,Object? failureSerial = null,}) {
  return _then(LegalDocumentState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as LegalDocumentDetails?,loadingLanguage: freezed == loadingLanguage ? _self.loadingLanguage : loadingLanguage // ignore: cast_nullable_to_non_nullable
as String?,selectedLanguage: freezed == selectedLanguage ? _self.selectedLanguage : selectedLanguage // ignore: cast_nullable_to_non_nullable
as String?,languageFailure: freezed == languageFailure ? _self.languageFailure : languageFailure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of LegalDocumentState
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


class _LegalDocumentState implements LegalDocumentState {
  const _LegalDocumentState({this.status = const StateStatus.initial(), this.retryButton = ButtonStatus.enabled, this.details, this.loadingLanguage, this.selectedLanguage, this.languageFailure, this.failureSerial = 0});
  

@override@JsonKey() final  StateStatus status;
/// Retry after the first load failed. While it loads the error stays on
/// screen.
@override@JsonKey() final  ButtonStatus retryButton;
/// The document shown; null until loaded.
@override final  LegalDocumentDetails? details;
/// The language being loaded after the reader picked it.
@override final  String? loadingLanguage;
/// The language whose chip is selected: the one being loaded, else the
/// one of the document shown.
@override final  String? selectedLanguage;
/// The last failed change of the language: the document shown stays.
/// [failureSerial] tells a new failure from the same one.
@override final  Failure? languageFailure;
@override@JsonKey() final  int failureSerial;

/// Create a copy of LegalDocumentState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegalDocumentStateCopyWith<_LegalDocumentState> get copyWith => __$LegalDocumentStateCopyWithImpl<_LegalDocumentState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegalDocumentState&&(identical(other.status, status) || other.status == status)&&(identical(other.retryButton, retryButton) || other.retryButton == retryButton)&&(identical(other.details, details) || other.details == details)&&(identical(other.loadingLanguage, loadingLanguage) || other.loadingLanguage == loadingLanguage)&&(identical(other.selectedLanguage, selectedLanguage) || other.selectedLanguage == selectedLanguage)&&(identical(other.languageFailure, languageFailure) || other.languageFailure == languageFailure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,retryButton,details,loadingLanguage,selectedLanguage,languageFailure,failureSerial);
}

@override
String toString() {
    return 'LegalDocumentState(status: $status, retryButton: $retryButton, details: $details, loadingLanguage: $loadingLanguage, selectedLanguage: $selectedLanguage, languageFailure: $languageFailure, failureSerial: $failureSerial)';
}


}

/// @nodoc
abstract mixin class _$LegalDocumentStateCopyWith<$Res> implements $LegalDocumentStateCopyWith<$Res> {
  factory _$LegalDocumentStateCopyWith(_LegalDocumentState value, $Res Function(_LegalDocumentState) _then) = __$LegalDocumentStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, ButtonStatus retryButton, LegalDocumentDetails? details, String? loadingLanguage, String? selectedLanguage, Failure? languageFailure, int failureSerial
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$LegalDocumentStateCopyWithImpl<$Res>
    implements _$LegalDocumentStateCopyWith<$Res> {
  __$LegalDocumentStateCopyWithImpl(this._self, this._then);

  final _LegalDocumentState _self;
  final $Res Function(_LegalDocumentState) _then;

/// Create a copy of LegalDocumentState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? retryButton = null,Object? details = freezed,Object? loadingLanguage = freezed,Object? selectedLanguage = freezed,Object? languageFailure = freezed,Object? failureSerial = null,}) {
  return _then(_LegalDocumentState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as LegalDocumentDetails?,loadingLanguage: freezed == loadingLanguage ? _self.loadingLanguage : loadingLanguage // ignore: cast_nullable_to_non_nullable
as String?,selectedLanguage: freezed == selectedLanguage ? _self.selectedLanguage : selectedLanguage // ignore: cast_nullable_to_non_nullable
as String?,languageFailure: freezed == languageFailure ? _self.languageFailure : languageFailure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of LegalDocumentState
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
