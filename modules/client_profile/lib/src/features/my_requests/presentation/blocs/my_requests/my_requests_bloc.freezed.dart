// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'my_requests_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MyRequestsEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MyRequestsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MyRequestsEvent()';
}


}

/// @nodoc
class $MyRequestsEventCopyWith<$Res>  {
$MyRequestsEventCopyWith(MyRequestsEvent _, $Res Function(MyRequestsEvent) __);
}



/// @nodoc


class _Started implements MyRequestsEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MyRequestsEvent.started()';
}


}




/// @nodoc


class _GroupChanged implements MyRequestsEvent {
  const _GroupChanged(this.group);
  

 final  RequestGroupFilter group;

/// Create a copy of MyRequestsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupChangedCopyWith<_GroupChanged> get copyWith => __$GroupChangedCopyWithImpl<_GroupChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupChanged&&(identical(other.group, group) || other.group == group));
}


@override
int get hashCode {
    return Object.hash(runtimeType,group);
}

@override
String toString() {
    return 'MyRequestsEvent.groupChanged(group: $group)';
}


}

/// @nodoc
abstract mixin class _$GroupChangedCopyWith<$Res> implements $MyRequestsEventCopyWith<$Res> {
  factory _$GroupChangedCopyWith(_GroupChanged value, $Res Function(_GroupChanged) _then) = __$GroupChangedCopyWithImpl;
@useResult
$Res call({
 RequestGroupFilter group
});




}
/// @nodoc
class __$GroupChangedCopyWithImpl<$Res>
    implements _$GroupChangedCopyWith<$Res> {
  __$GroupChangedCopyWithImpl(this._self, this._then);

  final _GroupChanged _self;
  final $Res Function(_GroupChanged) _then;

/// Create a copy of MyRequestsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? group = null,}) {
  return _then(_GroupChanged(
null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as RequestGroupFilter,
  ));
}


}

/// @nodoc
mixin _$MyRequestsState {

 RequestGroupFilter get group;/// The last loaded list of each chip; absent until it loaded once.
 Map<RequestGroupFilter, List<RequestItem>> get lists; StateStatus get status;/// The last failed load of the chip [group]. Kept while a retry runs, so
/// the error view stays on screen with Retry loading; cleared by a
/// successful load or a chip change.
 Failure? get failure;
/// Create a copy of MyRequestsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyRequestsStateCopyWith<MyRequestsState> get copyWith => _$MyRequestsStateCopyWithImpl<MyRequestsState>(this as MyRequestsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyRequestsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyRequestsState&&(identical(other.group, _this.group) || other.group == _this.group)&&const DeepCollectionEquality().equals(other.lists, _this.lists)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as MyRequestsState;
  return Object.hash(runtimeType,_this.group,const DeepCollectionEquality().hash(_this.lists),_this.status,_this.failure);
}

@override
String toString() {
  final _this = this as MyRequestsState;
  return 'MyRequestsState(group: ${_this.group}, lists: ${_this.lists}, status: ${_this.status}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $MyRequestsStateCopyWith<$Res>  {
  factory $MyRequestsStateCopyWith(MyRequestsState value, $Res Function(MyRequestsState) _then) = _$MyRequestsStateCopyWithImpl;
@useResult
$Res call({
 RequestGroupFilter group, Map<RequestGroupFilter, List<RequestItem>> lists, StateStatus status, Failure? failure
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$MyRequestsStateCopyWithImpl<$Res>
    implements $MyRequestsStateCopyWith<$Res> {
  _$MyRequestsStateCopyWithImpl(this._self, this._then);

  final MyRequestsState _self;
  final $Res Function(MyRequestsState) _then;

/// Create a copy of MyRequestsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? group = null,Object? lists = null,Object? status = null,Object? failure = freezed,}) {
  return _then(MyRequestsState(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as RequestGroupFilter,lists: null == lists ? _self.lists : lists // ignore: cast_nullable_to_non_nullable
as Map<RequestGroupFilter, List<RequestItem>>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of MyRequestsState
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


class _MyRequestsState implements MyRequestsState {
  const _MyRequestsState({this.group = RequestGroupFilter.active,  Map<RequestGroupFilter, List<RequestItem>> lists = const <RequestGroupFilter, List<RequestItem>>{}, this.status = const StateStatus.initial(), this.failure}): _lists = lists;
  

@override@JsonKey() final  RequestGroupFilter group;
/// The last loaded list of each chip; absent until it loaded once.
 final  Map<RequestGroupFilter, List<RequestItem>> _lists;
/// The last loaded list of each chip; absent until it loaded once.
@override@JsonKey() Map<RequestGroupFilter, List<RequestItem>> get lists {
  if (_lists is EqualUnmodifiableMapView) return _lists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_lists);
}

@override@JsonKey() final  StateStatus status;
/// The last failed load of the chip [group]. Kept while a retry runs, so
/// the error view stays on screen with Retry loading; cleared by a
/// successful load or a chip change.
@override final  Failure? failure;

/// Create a copy of MyRequestsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyRequestsStateCopyWith<_MyRequestsState> get copyWith => __$MyRequestsStateCopyWithImpl<_MyRequestsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyRequestsState&&(identical(other.group, group) || other.group == group)&&const DeepCollectionEquality().equals(other.lists, _lists)&&(identical(other.status, status) || other.status == status)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,group,const DeepCollectionEquality().hash(_lists),status,failure);
}

@override
String toString() {
    return 'MyRequestsState(group: $group, lists: $lists, status: $status, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$MyRequestsStateCopyWith<$Res> implements $MyRequestsStateCopyWith<$Res> {
  factory _$MyRequestsStateCopyWith(_MyRequestsState value, $Res Function(_MyRequestsState) _then) = __$MyRequestsStateCopyWithImpl;
@override @useResult
$Res call({
 RequestGroupFilter group, Map<RequestGroupFilter, List<RequestItem>> lists, StateStatus status, Failure? failure
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$MyRequestsStateCopyWithImpl<$Res>
    implements _$MyRequestsStateCopyWith<$Res> {
  __$MyRequestsStateCopyWithImpl(this._self, this._then);

  final _MyRequestsState _self;
  final $Res Function(_MyRequestsState) _then;

/// Create a copy of MyRequestsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? group = null,Object? lists = null,Object? status = null,Object? failure = freezed,}) {
  return _then(_MyRequestsState(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as RequestGroupFilter,lists: null == lists ? _self._lists : lists // ignore: cast_nullable_to_non_nullable
as Map<RequestGroupFilter, List<RequestItem>>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of MyRequestsState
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
