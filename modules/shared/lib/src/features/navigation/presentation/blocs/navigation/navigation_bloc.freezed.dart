// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'navigation_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NavigationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NavigationEvent()';
}


}





/// @nodoc


class NavigationOpenPath implements NavigationEvent {
  const NavigationOpenPath(this.path, {this.includePrefixMatches = false});
  

 final  String path;
@JsonKey() final  bool includePrefixMatches;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationOpenPath&&(identical(other.path, path) || other.path == path)&&(identical(other.includePrefixMatches, includePrefixMatches) || other.includePrefixMatches == includePrefixMatches));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path,includePrefixMatches);
}

@override
String toString() {
    return 'NavigationEvent.openPath(path: $path, includePrefixMatches: $includePrefixMatches)';
}


}




/// @nodoc


class NavigationPushPath implements NavigationEvent {
  const NavigationPushPath(this.path);
  

 final  String path;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationPushPath&&(identical(other.path, path) || other.path == path));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path);
}

@override
String toString() {
    return 'NavigationEvent.pushPath(path: $path)';
}


}




/// @nodoc


class NavigationLinkOpened implements NavigationEvent {
  const NavigationLinkOpened(this.path);
  

 final  String path;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationLinkOpened&&(identical(other.path, path) || other.path == path));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path);
}

@override
String toString() {
    return 'NavigationEvent.linkOpened(path: $path)';
}


}




/// @nodoc


class NavigationLinksReady implements NavigationEvent {
  const NavigationLinksReady();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationLinksReady);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NavigationEvent.linksReady()';
}


}




/// @nodoc


class NavigationPop implements NavigationEvent {
  const NavigationPop({this.result});
  

 final  Object? result;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationPop&&const DeepCollectionEquality().equals(other.result, result));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(result));
}

@override
String toString() {
    return 'NavigationEvent.pop(result: $result)';
}


}




/// @nodoc


class NavigationAuthenticated implements NavigationEvent {
  const NavigationAuthenticated();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationAuthenticated);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NavigationEvent.authenticated()';
}


}




/// @nodoc


class NavigationLoggedOut implements NavigationEvent {
  const NavigationLoggedOut();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationLoggedOut);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NavigationEvent.loggedOut()';
}


}




/// @nodoc


class NavigationUserRefreshRequested implements NavigationEvent {
  const NavigationUserRefreshRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationUserRefreshRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NavigationEvent.userRefreshRequested()';
}


}




/// @nodoc


class NavigationAccountDeletionRequested implements NavigationEvent {
  const NavigationAccountDeletionRequested(this.dueOn);
  

 final  DateTime dueOn;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationAccountDeletionRequested&&(identical(other.dueOn, dueOn) || other.dueOn == dueOn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dueOn);
}

@override
String toString() {
    return 'NavigationEvent.accountDeletionRequested(dueOn: $dueOn)';
}


}




/// @nodoc


class NavigationTabRequested implements NavigationEvent {
  const NavigationTabRequested(this.tab);
  

 final  ClientMainTab tab;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationTabRequested&&(identical(other.tab, tab) || other.tab == tab));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tab);
}

@override
String toString() {
    return 'NavigationEvent.tabRequested(tab: $tab)';
}


}




/// @nodoc


class NavigationTabTaken implements NavigationEvent {
  const NavigationTabTaken();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationTabTaken);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NavigationEvent.tabTaken()';
}


}




/// @nodoc
mixin _$NavigationState {

 ClientMainTab? get requestedTab; NavigationCommand? get command; int get commandCount; bool get linksReady; String? get heldLink;
/// Create a copy of NavigationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NavigationStateCopyWith<NavigationState> get copyWith => _$NavigationStateCopyWithImpl<NavigationState>(this as NavigationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NavigationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationState&&(identical(other.requestedTab, _this.requestedTab) || other.requestedTab == _this.requestedTab)&&(identical(other.command, _this.command) || other.command == _this.command)&&(identical(other.commandCount, _this.commandCount) || other.commandCount == _this.commandCount)&&(identical(other.linksReady, _this.linksReady) || other.linksReady == _this.linksReady)&&(identical(other.heldLink, _this.heldLink) || other.heldLink == _this.heldLink));
}


@override
int get hashCode {
  final _this = this as NavigationState;
  return Object.hash(runtimeType,_this.requestedTab,_this.command,_this.commandCount,_this.linksReady,_this.heldLink);
}

@override
String toString() {
  final _this = this as NavigationState;
  return 'NavigationState(requestedTab: ${_this.requestedTab}, command: ${_this.command}, commandCount: ${_this.commandCount}, linksReady: ${_this.linksReady}, heldLink: ${_this.heldLink})';
}


}

/// @nodoc
abstract mixin class $NavigationStateCopyWith<$Res>  {
  factory $NavigationStateCopyWith(NavigationState value, $Res Function(NavigationState) _then) = _$NavigationStateCopyWithImpl;
@useResult
$Res call({
 ClientMainTab? requestedTab, NavigationCommand? command, int commandCount, bool linksReady, String? heldLink
});




}
/// @nodoc
class _$NavigationStateCopyWithImpl<$Res>
    implements $NavigationStateCopyWith<$Res> {
  _$NavigationStateCopyWithImpl(this._self, this._then);

  final NavigationState _self;
  final $Res Function(NavigationState) _then;

/// Create a copy of NavigationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestedTab = freezed,Object? command = freezed,Object? commandCount = null,Object? linksReady = null,Object? heldLink = freezed,}) {
  return _then(NavigationState(
requestedTab: freezed == requestedTab ? _self.requestedTab : requestedTab // ignore: cast_nullable_to_non_nullable
as ClientMainTab?,command: freezed == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as NavigationCommand?,commandCount: null == commandCount ? _self.commandCount : commandCount // ignore: cast_nullable_to_non_nullable
as int,linksReady: null == linksReady ? _self.linksReady : linksReady // ignore: cast_nullable_to_non_nullable
as bool,heldLink: freezed == heldLink ? _self.heldLink : heldLink // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc


class _NavigationState implements NavigationState {
  const _NavigationState({this.requestedTab, this.command, this.commandCount = 0, this.linksReady = false, this.heldLink});
  

@override final  ClientMainTab? requestedTab;
@override final  NavigationCommand? command;
@override@JsonKey() final  int commandCount;
@override@JsonKey() final  bool linksReady;
@override final  String? heldLink;

/// Create a copy of NavigationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NavigationStateCopyWith<_NavigationState> get copyWith => __$NavigationStateCopyWithImpl<_NavigationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NavigationState&&(identical(other.requestedTab, requestedTab) || other.requestedTab == requestedTab)&&(identical(other.command, command) || other.command == command)&&(identical(other.commandCount, commandCount) || other.commandCount == commandCount)&&(identical(other.linksReady, linksReady) || other.linksReady == linksReady)&&(identical(other.heldLink, heldLink) || other.heldLink == heldLink));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestedTab,command,commandCount,linksReady,heldLink);
}

@override
String toString() {
    return 'NavigationState(requestedTab: $requestedTab, command: $command, commandCount: $commandCount, linksReady: $linksReady, heldLink: $heldLink)';
}


}

/// @nodoc
abstract mixin class _$NavigationStateCopyWith<$Res> implements $NavigationStateCopyWith<$Res> {
  factory _$NavigationStateCopyWith(_NavigationState value, $Res Function(_NavigationState) _then) = __$NavigationStateCopyWithImpl;
@override @useResult
$Res call({
 ClientMainTab? requestedTab, NavigationCommand? command, int commandCount, bool linksReady, String? heldLink
});




}
/// @nodoc
class __$NavigationStateCopyWithImpl<$Res>
    implements _$NavigationStateCopyWith<$Res> {
  __$NavigationStateCopyWithImpl(this._self, this._then);

  final _NavigationState _self;
  final $Res Function(_NavigationState) _then;

/// Create a copy of NavigationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestedTab = freezed,Object? command = freezed,Object? commandCount = null,Object? linksReady = null,Object? heldLink = freezed,}) {
  return _then(_NavigationState(
requestedTab: freezed == requestedTab ? _self.requestedTab : requestedTab // ignore: cast_nullable_to_non_nullable
as ClientMainTab?,command: freezed == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as NavigationCommand?,commandCount: null == commandCount ? _self.commandCount : commandCount // ignore: cast_nullable_to_non_nullable
as int,linksReady: null == linksReady ? _self.linksReady : linksReady // ignore: cast_nullable_to_non_nullable
as bool,heldLink: freezed == heldLink ? _self.heldLink : heldLink // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
