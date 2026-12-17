// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_editor_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileEditorEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileEditorEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfileEditorEvent()';
}


}

/// @nodoc
class $ProfileEditorEventCopyWith<$Res>  {
$ProfileEditorEventCopyWith(ProfileEditorEvent _, $Res Function(ProfileEditorEvent) __);
}



/// @nodoc


class _Started implements ProfileEditorEvent {
  const _Started({required this.languageCode});
  

 final  String languageCode;

/// Create a copy of ProfileEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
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
    return 'ProfileEditorEvent.started(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $ProfileEditorEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@useResult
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

/// Create a copy of ProfileEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_Started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _NameChanged implements ProfileEditorEvent {
  const _NameChanged(this.name);
  

 final  String name;

/// Create a copy of ProfileEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NameChangedCopyWith<_NameChanged> get copyWith => __$NameChangedCopyWithImpl<_NameChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NameChanged&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'ProfileEditorEvent.nameChanged(name: $name)';
}


}

/// @nodoc
abstract mixin class _$NameChangedCopyWith<$Res> implements $ProfileEditorEventCopyWith<$Res> {
  factory _$NameChangedCopyWith(_NameChanged value, $Res Function(_NameChanged) _then) = __$NameChangedCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class __$NameChangedCopyWithImpl<$Res>
    implements _$NameChangedCopyWith<$Res> {
  __$NameChangedCopyWithImpl(this._self, this._then);

  final _NameChanged _self;
  final $Res Function(_NameChanged) _then;

/// Create a copy of ProfileEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(_NameChanged(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _InterestToggled implements ProfileEditorEvent {
  const _InterestToggled({required this.id, required this.selected});
  

 final  String id;
 final  bool selected;

/// Create a copy of ProfileEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InterestToggledCopyWith<_InterestToggled> get copyWith => __$InterestToggledCopyWithImpl<_InterestToggled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InterestToggled&&(identical(other.id, id) || other.id == id)&&(identical(other.selected, selected) || other.selected == selected));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,selected);
}

@override
String toString() {
    return 'ProfileEditorEvent.interestToggled(id: $id, selected: $selected)';
}


}

/// @nodoc
abstract mixin class _$InterestToggledCopyWith<$Res> implements $ProfileEditorEventCopyWith<$Res> {
  factory _$InterestToggledCopyWith(_InterestToggled value, $Res Function(_InterestToggled) _then) = __$InterestToggledCopyWithImpl;
@useResult
$Res call({
 String id, bool selected
});




}
/// @nodoc
class __$InterestToggledCopyWithImpl<$Res>
    implements _$InterestToggledCopyWith<$Res> {
  __$InterestToggledCopyWithImpl(this._self, this._then);

  final _InterestToggled _self;
  final $Res Function(_InterestToggled) _then;

/// Create a copy of ProfileEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? selected = null,}) {
  return _then(_InterestToggled(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _LanguageToggled implements ProfileEditorEvent {
  const _LanguageToggled({required this.code, required this.selected});
  

 final  String code;
 final  bool selected;

/// Create a copy of ProfileEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LanguageToggledCopyWith<_LanguageToggled> get copyWith => __$LanguageToggledCopyWithImpl<_LanguageToggled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LanguageToggled&&(identical(other.code, code) || other.code == code)&&(identical(other.selected, selected) || other.selected == selected));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,selected);
}

@override
String toString() {
    return 'ProfileEditorEvent.languageToggled(code: $code, selected: $selected)';
}


}

/// @nodoc
abstract mixin class _$LanguageToggledCopyWith<$Res> implements $ProfileEditorEventCopyWith<$Res> {
  factory _$LanguageToggledCopyWith(_LanguageToggled value, $Res Function(_LanguageToggled) _then) = __$LanguageToggledCopyWithImpl;
@useResult
$Res call({
 String code, bool selected
});




}
/// @nodoc
class __$LanguageToggledCopyWithImpl<$Res>
    implements _$LanguageToggledCopyWith<$Res> {
  __$LanguageToggledCopyWithImpl(this._self, this._then);

  final _LanguageToggled _self;
  final $Res Function(_LanguageToggled) _then;

/// Create a copy of ProfileEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? selected = null,}) {
  return _then(_LanguageToggled(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _CityChanged implements ProfileEditorEvent {
  const _CityChanged(this.cityId);
  

 final  String cityId;

/// Create a copy of ProfileEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CityChangedCopyWith<_CityChanged> get copyWith => __$CityChangedCopyWithImpl<_CityChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CityChanged&&(identical(other.cityId, cityId) || other.cityId == cityId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,cityId);
}

@override
String toString() {
    return 'ProfileEditorEvent.cityChanged(cityId: $cityId)';
}


}

/// @nodoc
abstract mixin class _$CityChangedCopyWith<$Res> implements $ProfileEditorEventCopyWith<$Res> {
  factory _$CityChangedCopyWith(_CityChanged value, $Res Function(_CityChanged) _then) = __$CityChangedCopyWithImpl;
@useResult
$Res call({
 String cityId
});




}
/// @nodoc
class __$CityChangedCopyWithImpl<$Res>
    implements _$CityChangedCopyWith<$Res> {
  __$CityChangedCopyWithImpl(this._self, this._then);

  final _CityChanged _self;
  final $Res Function(_CityChanged) _then;

/// Create a copy of ProfileEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cityId = null,}) {
  return _then(_CityChanged(
null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _Saved implements ProfileEditorEvent {
  const _Saved();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Saved);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfileEditorEvent.saved()';
}


}




/// @nodoc
mixin _$ProfileEditorState {

/// Loading of the profile and the catalogs.
 StateStatus get loadStatus;/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
 Failure? get loadFailure;/// The saved profile and the catalogs; null until loaded.
 ProfileEditorData? get data;/// The values on screen; null until loaded.
 EditableProfile? get draft;/// The save request.
 StateStatus get saveStatus;
/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileEditorStateCopyWith<ProfileEditorState> get copyWith => _$ProfileEditorStateCopyWithImpl<ProfileEditorState>(this as ProfileEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileEditorState&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.data, _this.data) || other.data == _this.data)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.saveStatus, _this.saveStatus) || other.saveStatus == _this.saveStatus));
}


@override
int get hashCode {
  final _this = this as ProfileEditorState;
  return Object.hash(runtimeType,_this.loadStatus,_this.loadFailure,_this.data,_this.draft,_this.saveStatus);
}

@override
String toString() {
  final _this = this as ProfileEditorState;
  return 'ProfileEditorState(loadStatus: ${_this.loadStatus}, loadFailure: ${_this.loadFailure}, data: ${_this.data}, draft: ${_this.draft}, saveStatus: ${_this.saveStatus})';
}


}

/// @nodoc
abstract mixin class $ProfileEditorStateCopyWith<$Res>  {
  factory $ProfileEditorStateCopyWith(ProfileEditorState value, $Res Function(ProfileEditorState) _then) = _$ProfileEditorStateCopyWithImpl;
@useResult
$Res call({
 StateStatus loadStatus, Failure? loadFailure, ProfileEditorData? data, EditableProfile? draft, StateStatus saveStatus
});


$StateStatusCopyWith<$Res> get loadStatus;$StateStatusCopyWith<$Res> get saveStatus;

}
/// @nodoc
class _$ProfileEditorStateCopyWithImpl<$Res>
    implements $ProfileEditorStateCopyWith<$Res> {
  _$ProfileEditorStateCopyWithImpl(this._self, this._then);

  final ProfileEditorState _self;
  final $Res Function(ProfileEditorState) _then;

/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loadStatus = null,Object? loadFailure = freezed,Object? data = freezed,Object? draft = freezed,Object? saveStatus = null,}) {
  return _then(ProfileEditorState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ProfileEditorData?,draft: freezed == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EditableProfile?,saveStatus: null == saveStatus ? _self.saveStatus : saveStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,
  ));
}
/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get saveStatus {
  
  return $StateStatusCopyWith<$Res>(_self.saveStatus, (value) {
    return _then(_self.copyWith(saveStatus: value));
  });
}
}



/// @nodoc


class _ProfileEditorState extends ProfileEditorState {
  const _ProfileEditorState({this.loadStatus = const StateStatus.initial(), this.loadFailure, this.data, this.draft, this.saveStatus = const StateStatus.initial()}): super._();
  

/// Loading of the profile and the catalogs.
@override@JsonKey() final  StateStatus loadStatus;
/// The last failed load. Kept while a retry runs, so the error view stays
/// on screen with Retry loading; cleared by a successful load.
@override final  Failure? loadFailure;
/// The saved profile and the catalogs; null until loaded.
@override final  ProfileEditorData? data;
/// The values on screen; null until loaded.
@override final  EditableProfile? draft;
/// The save request.
@override@JsonKey() final  StateStatus saveStatus;

/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileEditorStateCopyWith<_ProfileEditorState> get copyWith => __$ProfileEditorStateCopyWithImpl<_ProfileEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileEditorState&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.data, data) || other.data == data)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.saveStatus, saveStatus) || other.saveStatus == saveStatus));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loadStatus,loadFailure,data,draft,saveStatus);
}

@override
String toString() {
    return 'ProfileEditorState(loadStatus: $loadStatus, loadFailure: $loadFailure, data: $data, draft: $draft, saveStatus: $saveStatus)';
}


}

/// @nodoc
abstract mixin class _$ProfileEditorStateCopyWith<$Res> implements $ProfileEditorStateCopyWith<$Res> {
  factory _$ProfileEditorStateCopyWith(_ProfileEditorState value, $Res Function(_ProfileEditorState) _then) = __$ProfileEditorStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus loadStatus, Failure? loadFailure, ProfileEditorData? data, EditableProfile? draft, StateStatus saveStatus
});


@override $StateStatusCopyWith<$Res> get loadStatus;@override $StateStatusCopyWith<$Res> get saveStatus;

}
/// @nodoc
class __$ProfileEditorStateCopyWithImpl<$Res>
    implements _$ProfileEditorStateCopyWith<$Res> {
  __$ProfileEditorStateCopyWithImpl(this._self, this._then);

  final _ProfileEditorState _self;
  final $Res Function(_ProfileEditorState) _then;

/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loadStatus = null,Object? loadFailure = freezed,Object? data = freezed,Object? draft = freezed,Object? saveStatus = null,}) {
  return _then(_ProfileEditorState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ProfileEditorData?,draft: freezed == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EditableProfile?,saveStatus: null == saveStatus ? _self.saveStatus : saveStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,
  ));
}

/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get saveStatus {
  
  return $StateStatusCopyWith<$Res>(_self.saveStatus, (value) {
    return _then(_self.copyWith(saveStatus: value));
  });
}
}

// dart format on
