import 'package:core/api/errors/api_error_interpreter.dart';
import 'package:core/api/models/account_state_report.dart';
import 'package:core/api/models/api_response.dart';
import 'package:core/api/models/session_end_reason.dart';
import 'package:core/domain/failures/failure.dart';

/// Reads nothing but the status code. It is what `ExceptionX.toFailure` falls
/// back to while an app has registered no [ApiErrorInterpreter].
final class StatusApiErrorInterpreter implements ApiErrorInterpreter {
  const StatusApiErrorInterpreter();

  @override
  Failure? failureOf(ApiResponse<dynamic> response, {required String source}) =>
      null;

  @override
  SessionEndReason sessionEndReasonOf(ApiResponse<dynamic>? response) =>
      SessionEndReason.expired;

  @override
  AccountStateReport? accountStateOf(ApiResponse<dynamic> response) => null;

  @override
  bool isServiceUnavailable(ApiResponse<dynamic> response) =>
      response.statusCode == 502 ||
      response.statusCode == 503 ||
      response.statusCode == 504;
}
