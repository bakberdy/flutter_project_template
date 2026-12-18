import 'package:core/api/models/account_state_report.dart';
import 'package:core/api/models/api_response.dart';
import 'package:core/api/models/session_end_reason.dart';
import 'package:core/domain/failures/failure.dart';

/// How the app reads the error answers of its backend. `core` never looks into
/// a response body itself, because every backend words its errors differently;
/// the app registers one implementation in dependency injection.
///
/// The template registers `SampleApiErrorInterpreter`, which reads the answers
/// of the sample data sources. A backend app writes its own and registers it in
/// place of the sample one.
abstract interface class ApiErrorInterpreter {
  /// The failure the error answer [response] stands for, with the message,
  /// the stable error code and the context values the screens use. Null when
  /// the answer carries no readable error: the caller then maps the status
  /// code alone.
  Failure? failureOf(ApiResponse<dynamic> response, {required String source});

  /// Why a refused refresh or an unauthorized answer ended the session.
  SessionEndReason sessionEndReasonOf(ApiResponse<dynamic>? response);

  /// What the answer says about the state of the account: a restricted
  /// account refusing an operation, or an account waiting for its deletion.
  /// Null when it says nothing about it.
  AccountStateReport? accountStateOf(ApiResponse<dynamic> response);

  /// Whether the answer means the whole service is unavailable (planned
  /// maintenance), as opposed to a failure of one request.
  bool isServiceUnavailable(ApiResponse<dynamic> response);
}
