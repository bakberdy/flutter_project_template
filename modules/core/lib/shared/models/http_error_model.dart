import 'package:core/domain/failures/failure.dart';
import 'package:json_annotation/json_annotation.dart';

part 'http_error_model.g.dart';

/// The backend error envelope `{message, code, details}` (contract
/// `ErrorResponse`).
@JsonSerializable(createToJson: false)
class HttpErrorModel {
  const HttpErrorModel({
    required this.message,
    required this.code,
    this.details,
  });

  factory HttpErrorModel.fromJson(Map<String, dynamic> json) =>
      _$HttpErrorModelFromJson(json);

  final String message;
  final int code;
  @JsonKey(fromJson: _detailsFromJson)
  final HttpErrorDetailsModel? details;

  static HttpErrorDetailsModel? _detailsFromJson(Object? json) {
    if (json is Map<String, dynamic> &&
        (json['status_code'] != null || json['error_code'] != null)) {
      return HttpErrorDetailsModel.fromJson(json);
    }
    return null;
  }
}

/// Contract `ErrorDetails`; only the fields the clients use.
@JsonSerializable(createToJson: false)
class HttpErrorDetailsModel {
  const HttpErrorDetailsModel({
    this.statusCode,
    this.fieldErrors,
    this.type = FailureType.snackbar,
    this.errorCode,
    this.retryAt,
    this.blockedUntil,
    this.attemptsLeft,
    this.offer,
    this.deletionDueOn,
    this.statusReason,
    this.appealCaseId,
  });

  factory HttpErrorDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$HttpErrorDetailsModelFromJson(json);

  final int? statusCode;
  final List<FieldErrorModel>? fieldErrors;
  @JsonKey(unknownEnumValue: FailureType.snackbar)
  final FailureType type;
  final String? errorCode;
  final DateTime? retryAt;
  final DateTime? blockedUntil;
  final int? attemptsLeft;
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final FailureOffer? offer;
  final DateTime? deletionDueOn;
  final String? statusReason;
  final String? appealCaseId;
}

@JsonSerializable(createToJson: false)
class FieldErrorModel {
  const FieldErrorModel({required this.fieldName, required this.message});

  factory FieldErrorModel.fromJson(Map<String, dynamic> json) =>
      _$FieldErrorModelFromJson(json);

  final String fieldName;
  final String message;
}
