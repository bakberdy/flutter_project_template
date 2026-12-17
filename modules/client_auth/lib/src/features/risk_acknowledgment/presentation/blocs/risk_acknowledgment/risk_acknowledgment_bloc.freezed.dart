// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'risk_acknowledgment_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RiskAcknowledgmentEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RiskAcknowledgmentEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RiskAcknowledgmentEvent()';
}


}

/// @nodoc
class $RiskAcknowledgmentEventCopyWith<$Res>  {
$RiskAcknowledgmentEventCopyWith(RiskAcknowledgmentEvent _, $Res Function(RiskAcknowledgmentEvent) __);
}



/// @nodoc


class RiskAcknowledgmentStarted implements RiskAcknowledgmentEvent {
  const RiskAcknowledgmentStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RiskAcknowledgmentStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RiskAcknowledgmentEvent.started()';
}


}




/// @nodoc


class RiskAcknowledgmentRetried implements RiskAcknowledgmentEvent {
  const RiskAcknowledgmentRetried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RiskAcknowledgmentRetried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RiskAcknowledgmentEvent.retried()';
}


}




/// @nodoc


class RiskAcknowledgmentCheckChanged implements RiskAcknowledgmentEvent {
  const RiskAcknowledgmentCheckChanged({required this.checked});
  

 final  bool checked;

/// Create a copy of RiskAcknowledgmentEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RiskAcknowledgmentCheckChangedCopyWith<RiskAcknowledgmentCheckChanged> get copyWith => _$RiskAcknowledgmentCheckChangedCopyWithImpl<RiskAcknowledgmentCheckChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RiskAcknowledgmentCheckChanged&&(identical(other.checked, checked) || other.checked == checked));
}


@override
int get hashCode {
    return Object.hash(runtimeType,checked);
}

@override
String toString() {
    return 'RiskAcknowledgmentEvent.checkChanged(checked: $checked)';
}


}

/// @nodoc
abstract mixin class $RiskAcknowledgmentCheckChangedCopyWith<$Res> implements $RiskAcknowledgmentEventCopyWith<$Res> {
  factory $RiskAcknowledgmentCheckChangedCopyWith(RiskAcknowledgmentCheckChanged value, $Res Function(RiskAcknowledgmentCheckChanged) _then) = _$RiskAcknowledgmentCheckChangedCopyWithImpl;
@useResult
$Res call({
 bool checked
});




}
/// @nodoc
class _$RiskAcknowledgmentCheckChangedCopyWithImpl<$Res>
    implements $RiskAcknowledgmentCheckChangedCopyWith<$Res> {
  _$RiskAcknowledgmentCheckChangedCopyWithImpl(this._self, this._then);

  final RiskAcknowledgmentCheckChanged _self;
  final $Res Function(RiskAcknowledgmentCheckChanged) _then;

/// Create a copy of RiskAcknowledgmentEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? checked = null,}) {
  return _then(RiskAcknowledgmentCheckChanged(
checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class RiskAcknowledgmentSubmitted implements RiskAcknowledgmentEvent {
  const RiskAcknowledgmentSubmitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RiskAcknowledgmentSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RiskAcknowledgmentEvent.submitted()';
}


}




/// @nodoc
mixin _$RiskAcknowledgmentState {

 StateStatus get loadStatus;/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
 bool get retrying; StateStatus get submitStatus; List<AcknowledgmentDocument> get documents; bool get checked;/// True once the acknowledgment is stored (or was already current).
 bool get accepted;
/// Create a copy of RiskAcknowledgmentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RiskAcknowledgmentStateCopyWith<RiskAcknowledgmentState> get copyWith => _$RiskAcknowledgmentStateCopyWithImpl<RiskAcknowledgmentState>(this as RiskAcknowledgmentState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RiskAcknowledgmentState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RiskAcknowledgmentState&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying)&&(identical(other.submitStatus, _this.submitStatus) || other.submitStatus == _this.submitStatus)&&const DeepCollectionEquality().equals(other.documents, _this.documents)&&(identical(other.checked, _this.checked) || other.checked == _this.checked)&&(identical(other.accepted, _this.accepted) || other.accepted == _this.accepted));
}


@override
int get hashCode {
  final _this = this as RiskAcknowledgmentState;
  return Object.hash(runtimeType,_this.loadStatus,_this.retrying,_this.submitStatus,const DeepCollectionEquality().hash(_this.documents),_this.checked,_this.accepted);
}

@override
String toString() {
  final _this = this as RiskAcknowledgmentState;
  return 'RiskAcknowledgmentState(loadStatus: ${_this.loadStatus}, retrying: ${_this.retrying}, submitStatus: ${_this.submitStatus}, documents: ${_this.documents}, checked: ${_this.checked}, accepted: ${_this.accepted})';
}


}

/// @nodoc
abstract mixin class $RiskAcknowledgmentStateCopyWith<$Res>  {
  factory $RiskAcknowledgmentStateCopyWith(RiskAcknowledgmentState value, $Res Function(RiskAcknowledgmentState) _then) = _$RiskAcknowledgmentStateCopyWithImpl;
@useResult
$Res call({
 StateStatus loadStatus, bool retrying, StateStatus submitStatus, List<AcknowledgmentDocument> documents, bool checked, bool accepted
});


$StateStatusCopyWith<$Res> get loadStatus;$StateStatusCopyWith<$Res> get submitStatus;

}
/// @nodoc
class _$RiskAcknowledgmentStateCopyWithImpl<$Res>
    implements $RiskAcknowledgmentStateCopyWith<$Res> {
  _$RiskAcknowledgmentStateCopyWithImpl(this._self, this._then);

  final RiskAcknowledgmentState _self;
  final $Res Function(RiskAcknowledgmentState) _then;

/// Create a copy of RiskAcknowledgmentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loadStatus = null,Object? retrying = null,Object? submitStatus = null,Object? documents = null,Object? checked = null,Object? accepted = null,}) {
  return _then(RiskAcknowledgmentState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<AcknowledgmentDocument>,checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as bool,accepted: null == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of RiskAcknowledgmentState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of RiskAcknowledgmentState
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


class _RiskAcknowledgmentState implements RiskAcknowledgmentState {
  const _RiskAcknowledgmentState({this.loadStatus = const StateStatus.initial(), this.retrying = false, this.submitStatus = const StateStatus.initial(),  List<AcknowledgmentDocument> documents = const <AcknowledgmentDocument>[], this.checked = false, this.accepted = false}): _documents = documents;
  

@override@JsonKey() final  StateStatus loadStatus;
/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
@override@JsonKey() final  bool retrying;
@override@JsonKey() final  StateStatus submitStatus;
 final  List<AcknowledgmentDocument> _documents;
@override@JsonKey() List<AcknowledgmentDocument> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}

@override@JsonKey() final  bool checked;
/// True once the acknowledgment is stored (or was already current).
@override@JsonKey() final  bool accepted;

/// Create a copy of RiskAcknowledgmentState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RiskAcknowledgmentStateCopyWith<_RiskAcknowledgmentState> get copyWith => __$RiskAcknowledgmentStateCopyWithImpl<_RiskAcknowledgmentState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RiskAcknowledgmentState&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.retrying, retrying) || other.retrying == retrying)&&(identical(other.submitStatus, submitStatus) || other.submitStatus == submitStatus)&&const DeepCollectionEquality().equals(other.documents, _documents)&&(identical(other.checked, checked) || other.checked == checked)&&(identical(other.accepted, accepted) || other.accepted == accepted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loadStatus,retrying,submitStatus,const DeepCollectionEquality().hash(_documents),checked,accepted);
}

@override
String toString() {
    return 'RiskAcknowledgmentState(loadStatus: $loadStatus, retrying: $retrying, submitStatus: $submitStatus, documents: $documents, checked: $checked, accepted: $accepted)';
}


}

/// @nodoc
abstract mixin class _$RiskAcknowledgmentStateCopyWith<$Res> implements $RiskAcknowledgmentStateCopyWith<$Res> {
  factory _$RiskAcknowledgmentStateCopyWith(_RiskAcknowledgmentState value, $Res Function(_RiskAcknowledgmentState) _then) = __$RiskAcknowledgmentStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus loadStatus, bool retrying, StateStatus submitStatus, List<AcknowledgmentDocument> documents, bool checked, bool accepted
});


@override $StateStatusCopyWith<$Res> get loadStatus;@override $StateStatusCopyWith<$Res> get submitStatus;

}
/// @nodoc
class __$RiskAcknowledgmentStateCopyWithImpl<$Res>
    implements _$RiskAcknowledgmentStateCopyWith<$Res> {
  __$RiskAcknowledgmentStateCopyWithImpl(this._self, this._then);

  final _RiskAcknowledgmentState _self;
  final $Res Function(_RiskAcknowledgmentState) _then;

/// Create a copy of RiskAcknowledgmentState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loadStatus = null,Object? retrying = null,Object? submitStatus = null,Object? documents = null,Object? checked = null,Object? accepted = null,}) {
  return _then(_RiskAcknowledgmentState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<AcknowledgmentDocument>,checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as bool,accepted: null == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of RiskAcknowledgmentState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of RiskAcknowledgmentState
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
