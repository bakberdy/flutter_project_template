import 'package:core/api/errors/api_error_interpreter.dart';
import 'package:core/api/models/account_state_report.dart';
import 'package:core/api/models/api_response.dart';
import 'package:core/api/models/session_end_reason.dart';
import 'package:core/data/sample_data_source.dart';
import 'package:core/domain/failures/failure.dart';
import 'package:core/domain/failures/field_failure.dart';
import 'package:injectable/injectable.dart';

/// Reads the error answers the sample data sources throw (see
/// `SampleCalls.backendError`):
///
/// ```json
/// {
///   "message": "OTP_CODE_INVALID",
///   "code": 422,
///   "details": {
///     "errorCode": "OTP_CODE_INVALID",
///     "type": "snackbar",
///     "fieldErrors": [{"field": "name", "message": "Too short"}],
///     "retryAt": "2026-01-01T10:00:00Z",
///     "blockedUntil": "2026-01-08T10:00:00Z",
///     "attemptsLeft": 2,
///     "deletionDueOn": "2026-02-01T00:00:00Z",
///     "statusReason": "Rules violation"
///   }
/// }
/// ```
///
/// Only `message` and `code` are required. The error codes `SESSION_REVOKED`,
/// `ACCOUNT_SUSPENDED`, `ACCOUNT_BANNED` and `ACCOUNT_DELETION_PENDING` also
/// end a session or switch the account state. A backend app does not use this
/// class: it writes an [ApiErrorInterpreter] for the answers of its own
/// server.
@Singleton(as: ApiErrorInterpreter)
final class SampleApiErrorInterpreter
    implements ApiErrorInterpreter, SampleDataSource {
  const SampleApiErrorInterpreter();

  @override
  Failure? failureOf(ApiResponse<dynamic> response, {required String source}) {
    final body = _body(response);
    if (body == null) return null;
    final message = body['message'];
    final code = body['code'];
    if (message is! String || code is! int) return null;
    final details = _details(body);
    final errorCode = _text(details?['errorCode']);
    // A 503 without a domain code is unavailability, not a backend answer.
    if (response.statusCode == 503 && errorCode == null) return null;

    return BackendFailure(
      message: message,
      source: source,
      details: FailureDetails(
        statusCode: _int(details?['statusCode']) ?? code,
        type: _type(details?['type']),
        fieldErrors: _fieldErrors(details?['fieldErrors']),
        errorCode: errorCode,
        retryAt: _date(details?['retryAt']),
        blockedUntil: _date(details?['blockedUntil']),
        attemptsLeft: _int(details?['attemptsLeft']),
        deletionDueOn: _date(details?['deletionDueOn']),
        statusReason: _text(details?['statusReason']),
      ),
    );
  }

  @override
  SessionEndReason sessionEndReasonOf(ApiResponse<dynamic>? response) =>
      _errorCode(response) == 'SESSION_REVOKED'
      ? SessionEndReason.revoked
      : SessionEndReason.expired;

  @override
  AccountStateReport? accountStateOf(ApiResponse<dynamic> response) {
    final details = _details(_body(response));
    final errorCode = _text(details?['errorCode']);
    return switch (errorCode) {
      'ACCOUNT_BANNED' || 'ACCOUNT_SUSPENDED' => AccountRestrictionReport(
        banned: errorCode == 'ACCOUNT_BANNED',
        blockedUntil: _date(details?['blockedUntil']),
        statusReason: _text(details?['statusReason']),
        blockedOperation: true,
      ),
      'ACCOUNT_DELETION_PENDING' => AccountDeletionPendingReport(
        dueOn: _date(details?['deletionDueOn']),
      ),
      _ => null,
    };
  }

  @override
  bool isServiceUnavailable(ApiResponse<dynamic> response) {
    final status = response.statusCode;
    if (status == 502 || status == 504) return true;
    if (status != 503) return false;
    return _errorCode(response) != 'DEPENDENCY_UNAVAILABLE';
  }

  static Map<String, dynamic>? _body(ApiResponse<dynamic>? response) {
    final data = response?.data;
    return data is Map<String, dynamic> ? data : null;
  }

  static Map<String, dynamic>? _details(Map<String, dynamic>? body) {
    final details = body?['details'];
    return details is Map<String, dynamic> ? details : null;
  }

  static String? _errorCode(ApiResponse<dynamic>? response) =>
      _text(_details(_body(response))?['errorCode']);

  static FailureType _type(Object? value) => FailureType.values.firstWhere(
    (type) => type.name == value,
    orElse: () => FailureType.snackbar,
  );

  static List<FieldFailure>? _fieldErrors(Object? value) {
    if (value is! List) return null;
    return [
      for (final item in value)
        if (item is Map && item['field'] is String && item['message'] is String)
          BackendFieldFailure(
            fieldName: item['field'] as String,
            message: item['message'] as String,
          ),
    ];
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static int? _int(Object? value) => value is int ? value : null;

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;
}
