// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'UserEvent()';
}


}





/// @nodoc


class UserRefreshRequested implements UserEvent, UserSessionEvent {
  const UserRefreshRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserRefreshRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'UserEvent.refreshRequested()';
}


}




/// @nodoc


class UserSignedOut implements UserEvent, UserSessionEvent {
  const UserSignedOut();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserSignedOut);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'UserEvent.signedOut()';
}


}




/// @nodoc


class UserAccountStateReported implements UserEvent, UserRestrictionEvent {
  const UserAccountStateReported(this.report);
  

 final  AccountStateReport report;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserAccountStateReported&&(identical(other.report, report) || other.report == report));
}


@override
int get hashCode {
    return Object.hash(runtimeType,report);
}

@override
String toString() {
    return 'UserEvent.accountStateReported(report: $report)';
}


}




/// @nodoc


class UserRestrictionEnded implements UserEvent, UserRestrictionEvent {
  const UserRestrictionEnded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserRestrictionEnded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'UserEvent.restrictionEnded()';
}


}




// dart format on
