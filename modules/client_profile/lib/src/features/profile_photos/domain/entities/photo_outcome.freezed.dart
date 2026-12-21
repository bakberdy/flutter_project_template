// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'photo_outcome.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhotoOutcome {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoOutcome);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoOutcome()';
}


}

/// @nodoc
class $PhotoOutcomeCopyWith<$Res>  {
$PhotoOutcomeCopyWith(PhotoOutcome _, $Res Function(PhotoOutcome) __);
}



/// @nodoc


class PhotoUpdated extends PhotoOutcome {
  const PhotoUpdated(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoUpdated);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoOutcome.updated()';
}


}




/// @nodoc


class PhotoRemoved extends PhotoOutcome {
  const PhotoRemoved(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoRemoved);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoOutcome.removed()';
}


}




/// @nodoc


class PhotoAccessDenied extends PhotoOutcome {
  const PhotoAccessDenied(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoAccessDenied);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoOutcome.accessDenied()';
}


}




/// @nodoc


class PhotoFailed extends PhotoOutcome {
  const PhotoFailed(this.failure): super._();
  

 final  Failure failure;

/// Create a copy of PhotoOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoFailedCopyWith<PhotoFailed> get copyWith => _$PhotoFailedCopyWithImpl<PhotoFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'PhotoOutcome.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PhotoFailedCopyWith<$Res> implements $PhotoOutcomeCopyWith<$Res> {
  factory $PhotoFailedCopyWith(PhotoFailed value, $Res Function(PhotoFailed) _then) = _$PhotoFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});




}
/// @nodoc
class _$PhotoFailedCopyWithImpl<$Res>
    implements $PhotoFailedCopyWith<$Res> {
  _$PhotoFailedCopyWithImpl(this._self, this._then);

  final PhotoFailed _self;
  final $Res Function(PhotoFailed) _then;

/// Create a copy of PhotoOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PhotoFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}


}

/// @nodoc


class PhotoUnchanged extends PhotoOutcome {
  const PhotoUnchanged(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoUnchanged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoOutcome.unchanged()';
}


}




// dart format on
