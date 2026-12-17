// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'http_error_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HttpErrorModel _$HttpErrorModelFromJson(Map<String, dynamic> json) =>
    HttpErrorModel(
      message: json['message'] as String,
      code: (json['code'] as num).toInt(),
      details: HttpErrorModel._detailsFromJson(json['details']),
    );

HttpErrorDetailsModel _$HttpErrorDetailsModelFromJson(
  Map<String, dynamic> json,
) => HttpErrorDetailsModel(
  statusCode: (json['status_code'] as num?)?.toInt(),
  fieldErrors: (json['field_errors'] as List<dynamic>?)
      ?.map((e) => FieldErrorModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  type:
      $enumDecodeNullable(
        _$FailureTypeEnumMap,
        json['type'],
        unknownValue: FailureType.snackbar,
      ) ??
      FailureType.snackbar,
  errorCode: json['error_code'] as String?,
  retryAt: json['retry_at'] == null
      ? null
      : DateTime.parse(json['retry_at'] as String),
  blockedUntil: json['blocked_until'] == null
      ? null
      : DateTime.parse(json['blocked_until'] as String),
  attemptsLeft: (json['attempts_left'] as num?)?.toInt(),
  offer: $enumDecodeNullable(
    _$FailureOfferEnumMap,
    json['offer'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  deletionDueOn: json['deletion_due_on'] == null
      ? null
      : DateTime.parse(json['deletion_due_on'] as String),
  statusReason: json['status_reason'] as String?,
  appealCaseId: json['appeal_case_id'] as String?,
);

const _$FailureTypeEnumMap = {
  FailureType.snackbar: 'snackbar',
  FailureType.banner: 'banner',
  FailureType.inline: 'inline',
  FailureType.alert: 'alert',
  FailureType.fullScreen: 'full_screen',
  FailureType.silent: 'silent',
};

const _$FailureOfferEnumMap = {
  FailureOffer.joinWaitlist: 'join_waitlist',
  FailureOffer.signInWithProvider: 'sign_in_with_provider',
  FailureOffer.openSettings: 'open_settings',
  FailureOffer.updateApp: 'update_app',
};

FieldErrorModel _$FieldErrorModelFromJson(Map<String, dynamic> json) =>
    FieldErrorModel(
      fieldName: json['field_name'] as String,
      message: json['message'] as String,
    );
