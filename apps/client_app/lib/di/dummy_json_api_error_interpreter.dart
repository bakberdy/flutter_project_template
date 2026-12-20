import 'package:core/core.dart';

/// Reads the error answers of the DummyJSON server, which carry only a text:
///
/// ```json
/// {"message": "Invalid credentials"}
/// ```
///
/// The server sends no error code, so the one answer the app tells apart, the
/// refused sign-in, gets the code `INVALID_CREDENTIALS`. Every other answer
/// with a message is a plain backend failure with its status code. The server
/// knows no restricted or deleted accounts and no maintenance notice.
final class DummyJsonApiErrorInterpreter implements ApiErrorInterpreter {
  const DummyJsonApiErrorInterpreter();

  static const _invalidCredentials = 'Invalid credentials';

  @override
  Failure? failureOf(ApiResponse<dynamic> response, {required String source}) {
    final data = response.data;
    if (data is! Map<String, dynamic>) return null;
    final message = data['message'];
    if (message is! String || message.trim().isEmpty) return null;
    final status = response.statusCode;
    if (_isUnavailable(status)) return null;
    return BackendFailure(
      message: message,
      source: source,
      details: FailureDetails(
        statusCode: status,
        errorCode: message == _invalidCredentials
            ? 'INVALID_CREDENTIALS'
            : null,
      ),
    );
  }

  @override
  SessionEndReason sessionEndReasonOf(ApiResponse<dynamic>? response) =>
      SessionEndReason.expired;

  @override
  AccountStateReport? accountStateOf(ApiResponse<dynamic> response) => null;

  @override
  bool isServiceUnavailable(ApiResponse<dynamic> response) {
    return _isUnavailable(response.statusCode);
  }

  static bool _isUnavailable(int status) =>
      status == 502 || status == 503 || status == 504;
}
