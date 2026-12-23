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
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfileEditorEvent.started()';
}


}




/// @nodoc


class _Closed implements ProfileEditorEvent {
  const _Closed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Closed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfileEditorEvent.closed()';
}


}




/// @nodoc


class _Retried implements ProfileEditorEvent {
  const _Retried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Retried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfileEditorEvent.retried()';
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

/// The screen: loading the profile, or the last failure of the load or
/// of the save.
 StateStatus get status;/// The saved profile; null until loaded.
 EditableProfile? get saved;/// The values on screen; null until loaded.
 EditableProfile? get draft;/// The display name field; its failure is a rejected name.
 FieldState<String> get name;/// The screen can be left without asking: nothing changed, or the
/// change is being saved.
 bool get leaveFreely;/// Retry after a failed load. While it loads the error stays on screen.
 ButtonStatus get retryButton;/// "Done": enabled while the draft differs from the saved profile.
 ButtonStatus get saveButton;/// Which opening of the editor this is: a load or save of an earlier one
/// leaves the fields of this one alone.
 int get opening;/// How many pages of the editor are there: two for a moment when it opens
/// again while the earlier page still closes.
 int get pages;/// How many saves went through while the Profile tab is there.
 int get saves;
/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileEditorStateCopyWith<ProfileEditorState> get copyWith => _$ProfileEditorStateCopyWithImpl<ProfileEditorState>(this as ProfileEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileEditorState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.leaveFreely, _this.leaveFreely) || other.leaveFreely == _this.leaveFreely)&&(identical(other.retryButton, _this.retryButton) || other.retryButton == _this.retryButton)&&(identical(other.saveButton, _this.saveButton) || other.saveButton == _this.saveButton)&&(identical(other.opening, _this.opening) || other.opening == _this.opening)&&(identical(other.pages, _this.pages) || other.pages == _this.pages)&&(identical(other.saves, _this.saves) || other.saves == _this.saves));
}


@override
int get hashCode {
  final _this = this as ProfileEditorState;
  return Object.hash(runtimeType,_this.status,_this.saved,_this.draft,_this.name,_this.leaveFreely,_this.retryButton,_this.saveButton,_this.opening,_this.pages,_this.saves);
}

@override
String toString() {
  final _this = this as ProfileEditorState;
  return 'ProfileEditorState(status: ${_this.status}, saved: ${_this.saved}, draft: ${_this.draft}, name: ${_this.name}, leaveFreely: ${_this.leaveFreely}, retryButton: ${_this.retryButton}, saveButton: ${_this.saveButton}, opening: ${_this.opening}, pages: ${_this.pages}, saves: ${_this.saves})';
}


}

/// @nodoc
abstract mixin class $ProfileEditorStateCopyWith<$Res>  {
  factory $ProfileEditorStateCopyWith(ProfileEditorState value, $Res Function(ProfileEditorState) _then) = _$ProfileEditorStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, EditableProfile? saved, EditableProfile? draft, FieldState<String> name, bool leaveFreely, ButtonStatus retryButton, ButtonStatus saveButton, int opening, int pages, int saves
});


$StateStatusCopyWith<$Res> get status;$FieldStateCopyWith<String, $Res> get name;

}
/// @nodoc
class _$ProfileEditorStateCopyWithImpl<$Res>
    implements $ProfileEditorStateCopyWith<$Res> {
  _$ProfileEditorStateCopyWithImpl(this._self, this._then);

  final ProfileEditorState _self;
  final $Res Function(ProfileEditorState) _then;

/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? saved = freezed,Object? draft = freezed,Object? name = null,Object? leaveFreely = null,Object? retryButton = null,Object? saveButton = null,Object? opening = null,Object? pages = null,Object? saves = null,}) {
  return _then(ProfileEditorState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,saved: freezed == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as EditableProfile?,draft: freezed == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EditableProfile?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as FieldState<String>,leaveFreely: null == leaveFreely ? _self.leaveFreely : leaveFreely // ignore: cast_nullable_to_non_nullable
as bool,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,saveButton: null == saveButton ? _self.saveButton : saveButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,opening: null == opening ? _self.opening : opening // ignore: cast_nullable_to_non_nullable
as int,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as int,saves: null == saves ? _self.saves : saves // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldStateCopyWith<String, $Res> get name {
  
  return $FieldStateCopyWith<String, $Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}



/// @nodoc


class _ProfileEditorState implements ProfileEditorState {
  const _ProfileEditorState({this.status = const StateStatus.initial(), this.saved, this.draft, this.name = const FieldState<String>(value: ''), this.leaveFreely = true, this.retryButton = ButtonStatus.enabled, this.saveButton = ButtonStatus.disabled, this.opening = 0, this.pages = 0, this.saves = 0});
  

/// The screen: loading the profile, or the last failure of the load or
/// of the save.
@override@JsonKey() final  StateStatus status;
/// The saved profile; null until loaded.
@override final  EditableProfile? saved;
/// The values on screen; null until loaded.
@override final  EditableProfile? draft;
/// The display name field; its failure is a rejected name.
@override@JsonKey() final  FieldState<String> name;
/// The screen can be left without asking: nothing changed, or the
/// change is being saved.
@override@JsonKey() final  bool leaveFreely;
/// Retry after a failed load. While it loads the error stays on screen.
@override@JsonKey() final  ButtonStatus retryButton;
/// "Done": enabled while the draft differs from the saved profile.
@override@JsonKey() final  ButtonStatus saveButton;
/// Which opening of the editor this is: a load or save of an earlier one
/// leaves the fields of this one alone.
@override@JsonKey() final  int opening;
/// How many pages of the editor are there: two for a moment when it opens
/// again while the earlier page still closes.
@override@JsonKey() final  int pages;
/// How many saves went through while the Profile tab is there.
@override@JsonKey() final  int saves;

/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileEditorStateCopyWith<_ProfileEditorState> get copyWith => __$ProfileEditorStateCopyWithImpl<_ProfileEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileEditorState&&(identical(other.status, status) || other.status == status)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.name, name) || other.name == name)&&(identical(other.leaveFreely, leaveFreely) || other.leaveFreely == leaveFreely)&&(identical(other.retryButton, retryButton) || other.retryButton == retryButton)&&(identical(other.saveButton, saveButton) || other.saveButton == saveButton)&&(identical(other.opening, opening) || other.opening == opening)&&(identical(other.pages, pages) || other.pages == pages)&&(identical(other.saves, saves) || other.saves == saves));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,saved,draft,name,leaveFreely,retryButton,saveButton,opening,pages,saves);
}

@override
String toString() {
    return 'ProfileEditorState(status: $status, saved: $saved, draft: $draft, name: $name, leaveFreely: $leaveFreely, retryButton: $retryButton, saveButton: $saveButton, opening: $opening, pages: $pages, saves: $saves)';
}


}

/// @nodoc
abstract mixin class _$ProfileEditorStateCopyWith<$Res> implements $ProfileEditorStateCopyWith<$Res> {
  factory _$ProfileEditorStateCopyWith(_ProfileEditorState value, $Res Function(_ProfileEditorState) _then) = __$ProfileEditorStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, EditableProfile? saved, EditableProfile? draft, FieldState<String> name, bool leaveFreely, ButtonStatus retryButton, ButtonStatus saveButton, int opening, int pages, int saves
});


@override $StateStatusCopyWith<$Res> get status;@override $FieldStateCopyWith<String, $Res> get name;

}
/// @nodoc
class __$ProfileEditorStateCopyWithImpl<$Res>
    implements _$ProfileEditorStateCopyWith<$Res> {
  __$ProfileEditorStateCopyWithImpl(this._self, this._then);

  final _ProfileEditorState _self;
  final $Res Function(_ProfileEditorState) _then;

/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? saved = freezed,Object? draft = freezed,Object? name = null,Object? leaveFreely = null,Object? retryButton = null,Object? saveButton = null,Object? opening = null,Object? pages = null,Object? saves = null,}) {
  return _then(_ProfileEditorState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,saved: freezed == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as EditableProfile?,draft: freezed == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EditableProfile?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as FieldState<String>,leaveFreely: null == leaveFreely ? _self.leaveFreely : leaveFreely // ignore: cast_nullable_to_non_nullable
as bool,retryButton: null == retryButton ? _self.retryButton : retryButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,saveButton: null == saveButton ? _self.saveButton : saveButton // ignore: cast_nullable_to_non_nullable
as ButtonStatus,opening: null == opening ? _self.opening : opening // ignore: cast_nullable_to_non_nullable
as int,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as int,saves: null == saves ? _self.saves : saves // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of ProfileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldStateCopyWith<String, $Res> get name {
  
  return $FieldStateCopyWith<String, $Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}

// dart format on
