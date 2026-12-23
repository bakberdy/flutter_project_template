import 'package:dio/dio.dart';

/// Cancels the requests it is passed to. Dio's own token holds the state.
class ApiCancelToken {
  final CancelToken _token = CancelToken();

  void cancel([String? reason]) {
    if (!isCancelled) _token.cancel(reason);
  }

  bool get isCancelled => _token.isCancelled;

  /// The token a request of this client carries.
  CancelToken toCancelToken() => _token;
}
