// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'registration_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RegistrationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrationEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RegistrationEvent()';
}


}

/// @nodoc
class $RegistrationEventCopyWith<$Res>  {
$RegistrationEventCopyWith(RegistrationEvent _, $Res Function(RegistrationEvent) __);
}



/// @nodoc


class _Started implements RegistrationEvent {
  const _Started({required this.languageCode, this.resetConsents = false});
  

 final  String languageCode;
@JsonKey() final  bool resetConsents;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.resetConsents, resetConsents) || other.resetConsents == resetConsents));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode,resetConsents);
}

@override
String toString() {
    return 'RegistrationEvent.started(languageCode: $languageCode, resetConsents: $resetConsents)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@useResult
$Res call({
 String languageCode, bool resetConsents
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,Object? resetConsents = null,}) {
  return _then(_Started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,resetConsents: null == resetConsents ? _self.resetConsents : resetConsents // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _C1Changed implements RegistrationEvent {
  const _C1Changed({required this.granted});
  

 final  bool granted;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$C1ChangedCopyWith<_C1Changed> get copyWith => __$C1ChangedCopyWithImpl<_C1Changed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _C1Changed&&(identical(other.granted, granted) || other.granted == granted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,granted);
}

@override
String toString() {
    return 'RegistrationEvent.c1Changed(granted: $granted)';
}


}

/// @nodoc
abstract mixin class _$C1ChangedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
  factory _$C1ChangedCopyWith(_C1Changed value, $Res Function(_C1Changed) _then) = __$C1ChangedCopyWithImpl;
@useResult
$Res call({
 bool granted
});




}
/// @nodoc
class __$C1ChangedCopyWithImpl<$Res>
    implements _$C1ChangedCopyWith<$Res> {
  __$C1ChangedCopyWithImpl(this._self, this._then);

  final _C1Changed _self;
  final $Res Function(_C1Changed) _then;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? granted = null,}) {
  return _then(_C1Changed(
granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _C5Changed implements RegistrationEvent {
  const _C5Changed({required this.granted});
  

 final  bool granted;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$C5ChangedCopyWith<_C5Changed> get copyWith => __$C5ChangedCopyWithImpl<_C5Changed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _C5Changed&&(identical(other.granted, granted) || other.granted == granted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,granted);
}

@override
String toString() {
    return 'RegistrationEvent.c5Changed(granted: $granted)';
}


}

/// @nodoc
abstract mixin class _$C5ChangedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
  factory _$C5ChangedCopyWith(_C5Changed value, $Res Function(_C5Changed) _then) = __$C5ChangedCopyWithImpl;
@useResult
$Res call({
 bool granted
});




}
/// @nodoc
class __$C5ChangedCopyWithImpl<$Res>
    implements _$C5ChangedCopyWith<$Res> {
  __$C5ChangedCopyWithImpl(this._self, this._then);

  final _C5Changed _self;
  final $Res Function(_C5Changed) _then;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? granted = null,}) {
  return _then(_C5Changed(
granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _DateOfBirthChanged implements RegistrationEvent {
  const _DateOfBirthChanged(this.dateOfBirth);
  

 final  DateTime? dateOfBirth;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DateOfBirthChangedCopyWith<_DateOfBirthChanged> get copyWith => __$DateOfBirthChangedCopyWithImpl<_DateOfBirthChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DateOfBirthChanged&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dateOfBirth);
}

@override
String toString() {
    return 'RegistrationEvent.dateOfBirthChanged(dateOfBirth: $dateOfBirth)';
}


}

/// @nodoc
abstract mixin class _$DateOfBirthChangedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
  factory _$DateOfBirthChangedCopyWith(_DateOfBirthChanged value, $Res Function(_DateOfBirthChanged) _then) = __$DateOfBirthChangedCopyWithImpl;
@useResult
$Res call({
 DateTime? dateOfBirth
});




}
/// @nodoc
class __$DateOfBirthChangedCopyWithImpl<$Res>
    implements _$DateOfBirthChangedCopyWith<$Res> {
  __$DateOfBirthChangedCopyWithImpl(this._self, this._then);

  final _DateOfBirthChanged _self;
  final $Res Function(_DateOfBirthChanged) _then;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? dateOfBirth = freezed,}) {
  return _then(_DateOfBirthChanged(
freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc


class _DisplayNameChanged implements RegistrationEvent {
  const _DisplayNameChanged(this.displayName);
  

 final  String displayName;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DisplayNameChangedCopyWith<_DisplayNameChanged> get copyWith => __$DisplayNameChangedCopyWithImpl<_DisplayNameChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DisplayNameChanged&&(identical(other.displayName, displayName) || other.displayName == displayName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,displayName);
}

@override
String toString() {
    return 'RegistrationEvent.displayNameChanged(displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class _$DisplayNameChangedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
  factory _$DisplayNameChangedCopyWith(_DisplayNameChanged value, $Res Function(_DisplayNameChanged) _then) = __$DisplayNameChangedCopyWithImpl;
@useResult
$Res call({
 String displayName
});




}
/// @nodoc
class __$DisplayNameChangedCopyWithImpl<$Res>
    implements _$DisplayNameChangedCopyWith<$Res> {
  __$DisplayNameChangedCopyWithImpl(this._self, this._then);

  final _DisplayNameChanged _self;
  final $Res Function(_DisplayNameChanged) _then;

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? displayName = null,}) {
  return _then(_DisplayNameChanged(
null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _InterestToggled implements RegistrationEvent {
  const _InterestToggled({required this.id, required this.selected});
  

 final  String id;
 final  bool selected;

/// Create a copy of RegistrationEvent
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
    return 'RegistrationEvent.interestToggled(id: $id, selected: $selected)';
}


}

/// @nodoc
abstract mixin class _$InterestToggledCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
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

/// Create a copy of RegistrationEvent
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


class _CityChanged implements RegistrationEvent {
  const _CityChanged(this.cityId);
  

 final  String cityId;

/// Create a copy of RegistrationEvent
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
    return 'RegistrationEvent.cityChanged(cityId: $cityId)';
}


}

/// @nodoc
abstract mixin class _$CityChangedCopyWith<$Res> implements $RegistrationEventCopyWith<$Res> {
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

/// Create a copy of RegistrationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cityId = null,}) {
  return _then(_CityChanged(
null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _Submitted implements RegistrationEvent {
  const _Submitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Submitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RegistrationEvent.submitted()';
}


}




/// @nodoc
mixin _$RegistrationState {

/// The language of the latest load.
 String? get languageCode;/// Loading of the documents and catalogs.
 StateStatus get loadStatus;/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
 bool get retrying;/// Set once loaded.
 RegistrationData? get data;/// C1 and C5 start unticked (BRQ-01 R9).
 bool get c1Granted; bool get c5Granted;/// A calendar date from the date field.
 DateTime? get dateOfBirth;/// As typed.
 String get displayName; Set<String> get interestIds;/// Preselected with the default city once loaded.
 String? get cityId;/// Creation of the account.
 StateStatus get submitStatus;
/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrationStateCopyWith<RegistrationState> get copyWith => _$RegistrationStateCopyWithImpl<RegistrationState>(this as RegistrationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RegistrationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrationState&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode)&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying)&&(identical(other.data, _this.data) || other.data == _this.data)&&(identical(other.c1Granted, _this.c1Granted) || other.c1Granted == _this.c1Granted)&&(identical(other.c5Granted, _this.c5Granted) || other.c5Granted == _this.c5Granted)&&(identical(other.dateOfBirth, _this.dateOfBirth) || other.dateOfBirth == _this.dateOfBirth)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&const DeepCollectionEquality().equals(other.interestIds, _this.interestIds)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.submitStatus, _this.submitStatus) || other.submitStatus == _this.submitStatus));
}


@override
int get hashCode {
  final _this = this as RegistrationState;
  return Object.hash(runtimeType,_this.languageCode,_this.loadStatus,_this.retrying,_this.data,_this.c1Granted,_this.c5Granted,_this.dateOfBirth,_this.displayName,const DeepCollectionEquality().hash(_this.interestIds),_this.cityId,_this.submitStatus);
}

@override
String toString() {
  final _this = this as RegistrationState;
  return 'RegistrationState(languageCode: ${_this.languageCode}, loadStatus: ${_this.loadStatus}, retrying: ${_this.retrying}, data: ${_this.data}, c1Granted: ${_this.c1Granted}, c5Granted: ${_this.c5Granted}, dateOfBirth: ${_this.dateOfBirth}, displayName: ${_this.displayName}, interestIds: ${_this.interestIds}, cityId: ${_this.cityId}, submitStatus: ${_this.submitStatus})';
}


}

/// @nodoc
abstract mixin class $RegistrationStateCopyWith<$Res>  {
  factory $RegistrationStateCopyWith(RegistrationState value, $Res Function(RegistrationState) _then) = _$RegistrationStateCopyWithImpl;
@useResult
$Res call({
 String? languageCode, StateStatus loadStatus, bool retrying, RegistrationData? data, bool c1Granted, bool c5Granted, DateTime? dateOfBirth, String displayName, Set<String> interestIds, String? cityId, StateStatus submitStatus
});


$StateStatusCopyWith<$Res> get loadStatus;$StateStatusCopyWith<$Res> get submitStatus;

}
/// @nodoc
class _$RegistrationStateCopyWithImpl<$Res>
    implements $RegistrationStateCopyWith<$Res> {
  _$RegistrationStateCopyWithImpl(this._self, this._then);

  final RegistrationState _self;
  final $Res Function(RegistrationState) _then;

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? languageCode = freezed,Object? loadStatus = null,Object? retrying = null,Object? data = freezed,Object? c1Granted = null,Object? c5Granted = null,Object? dateOfBirth = freezed,Object? displayName = null,Object? interestIds = null,Object? cityId = freezed,Object? submitStatus = null,}) {
  return _then(RegistrationState(
languageCode: freezed == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String?,loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as RegistrationData?,c1Granted: null == c1Granted ? _self.c1Granted : c1Granted // ignore: cast_nullable_to_non_nullable
as bool,c5Granted: null == c5Granted ? _self.c5Granted : c5Granted // ignore: cast_nullable_to_non_nullable
as bool,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,interestIds: null == interestIds ? _self.interestIds : interestIds // ignore: cast_nullable_to_non_nullable
as Set<String>,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,
  ));
}
/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get submitStatus {
  
  return $StateStatusCopyWith<$Res>(_self.submitStatus, (value) {
    return _then(_self.copyWith(submitStatus: value));
  });
}
}



/// @nodoc


class _RegistrationState implements RegistrationState {
  const _RegistrationState({this.languageCode, this.loadStatus = const StateStatus.initial(), this.retrying = false, this.data, this.c1Granted = false, this.c5Granted = false, this.dateOfBirth, this.displayName = '',  Set<String> interestIds = const <String>{}, this.cityId, this.submitStatus = const StateStatus.initial()}): _interestIds = interestIds;
  

/// The language of the latest load.
@override final  String? languageCode;
/// Loading of the documents and catalogs.
@override@JsonKey() final  StateStatus loadStatus;
/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
@override@JsonKey() final  bool retrying;
/// Set once loaded.
@override final  RegistrationData? data;
/// C1 and C5 start unticked (BRQ-01 R9).
@override@JsonKey() final  bool c1Granted;
@override@JsonKey() final  bool c5Granted;
/// A calendar date from the date field.
@override final  DateTime? dateOfBirth;
/// As typed.
@override@JsonKey() final  String displayName;
 final  Set<String> _interestIds;
@override@JsonKey() Set<String> get interestIds {
  if (_interestIds is EqualUnmodifiableSetView) return _interestIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_interestIds);
}

/// Preselected with the default city once loaded.
@override final  String? cityId;
/// Creation of the account.
@override@JsonKey() final  StateStatus submitStatus;

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegistrationStateCopyWith<_RegistrationState> get copyWith => __$RegistrationStateCopyWithImpl<_RegistrationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegistrationState&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.retrying, retrying) || other.retrying == retrying)&&(identical(other.data, data) || other.data == data)&&(identical(other.c1Granted, c1Granted) || other.c1Granted == c1Granted)&&(identical(other.c5Granted, c5Granted) || other.c5Granted == c5Granted)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&const DeepCollectionEquality().equals(other.interestIds, _interestIds)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.submitStatus, submitStatus) || other.submitStatus == submitStatus));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode,loadStatus,retrying,data,c1Granted,c5Granted,dateOfBirth,displayName,const DeepCollectionEquality().hash(_interestIds),cityId,submitStatus);
}

@override
String toString() {
    return 'RegistrationState(languageCode: $languageCode, loadStatus: $loadStatus, retrying: $retrying, data: $data, c1Granted: $c1Granted, c5Granted: $c5Granted, dateOfBirth: $dateOfBirth, displayName: $displayName, interestIds: $interestIds, cityId: $cityId, submitStatus: $submitStatus)';
}


}

/// @nodoc
abstract mixin class _$RegistrationStateCopyWith<$Res> implements $RegistrationStateCopyWith<$Res> {
  factory _$RegistrationStateCopyWith(_RegistrationState value, $Res Function(_RegistrationState) _then) = __$RegistrationStateCopyWithImpl;
@override @useResult
$Res call({
 String? languageCode, StateStatus loadStatus, bool retrying, RegistrationData? data, bool c1Granted, bool c5Granted, DateTime? dateOfBirth, String displayName, Set<String> interestIds, String? cityId, StateStatus submitStatus
});


@override $StateStatusCopyWith<$Res> get loadStatus;@override $StateStatusCopyWith<$Res> get submitStatus;

}
/// @nodoc
class __$RegistrationStateCopyWithImpl<$Res>
    implements _$RegistrationStateCopyWith<$Res> {
  __$RegistrationStateCopyWithImpl(this._self, this._then);

  final _RegistrationState _self;
  final $Res Function(_RegistrationState) _then;

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? languageCode = freezed,Object? loadStatus = null,Object? retrying = null,Object? data = freezed,Object? c1Granted = null,Object? c5Granted = null,Object? dateOfBirth = freezed,Object? displayName = null,Object? interestIds = null,Object? cityId = freezed,Object? submitStatus = null,}) {
  return _then(_RegistrationState(
languageCode: freezed == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String?,loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as RegistrationData?,c1Granted: null == c1Granted ? _self.c1Granted : c1Granted // ignore: cast_nullable_to_non_nullable
as bool,c5Granted: null == c5Granted ? _self.c5Granted : c5Granted // ignore: cast_nullable_to_non_nullable
as bool,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,interestIds: null == interestIds ? _self._interestIds : interestIds // ignore: cast_nullable_to_non_nullable
as Set<String>,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,
  ));
}

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get submitStatus {
  
  return $StateStatusCopyWith<$Res>(_self.submitStatus, (value) {
    return _then(_self.copyWith(submitStatus: value));
  });
}
}

// dart format on
