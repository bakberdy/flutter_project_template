import 'dart:developer' as developer;

import 'package:core/api/errors/api_error_interpreter.dart';
import 'package:core/api/internal/auth_token_refresher.dart';
import 'package:core/api/internal/extensions.dart';
import 'package:core/api/models/account_state_report.dart';
import 'package:core/api/models/session_end_reason.dart';
import 'package:core/api/storage/token_storage.dart';
import 'package:core/utils/constants/api_constants.dart';
import 'package:dio/dio.dart';

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(
    this._dio,
    this._tokenRefresher,
    this._tokenStorage,
    this._errors, {
    this.onUnauthorized,
    this.onAccountState,
  });

  final Dio _dio;
  final AuthTokenRefresher _tokenRefresher;
  final TokenStorage _tokenStorage;
  final ApiErrorInterpreter _errors;

  /// Called once when the session has ended and the tokens are cleared,
  /// with the reason. A refused request that was sent without a token is told
  /// too, every time: only the app knows whether anyone was signed in.
  final void Function(SessionEndReason reason)? onUnauthorized;

  /// Told when an answer shows the account is restricted or pending
  /// deletion: a refused operation of a restricted session, or a refresh
  /// refused for a pending deletion.
  final void Function(AccountStateReport report)? onAccountState;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _tokenStorage.getAccessToken();
      if (token != null) {
        options.headers[ApiConstants.authorizationHeader] =
            '${ApiConstants.bearerPrefix} $token';
      }
    } on Exception catch (_) {}

    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final refused = err.response;
    if (refused != null && refused.statusCode == 403) {
      // A restricted session refused an operation it may not use: the app
      // switches to the restricted state, unless another account is signed in
      // by now. The request fails as before.
      final report = _errors.accountStateOf(refused.toApiResponse());
      if (report is AccountRestrictionReport &&
          !await _tokenRefresher.isOfAnotherAccount(err.requestOptions)) {
        onAccountState?.call(report);
      }
    }
    if (err.response?.statusCode != 401) return handler.next(err);
    return _handleUnauthorized(err, handler);
  }

  /// Answers the 401 of [err] by sending its request again with another access
  /// token. A second 401 is answered the same way, for the last time: a token
  /// can expire before it is sent, while the app is suspended or the request
  /// waits for its turn.
  Future<void> _handleUnauthorized(
    DioException err,
    ErrorInterceptorHandler handler, {
    bool isLastTry = false,
  }) async {
    final silent =
        err.requestOptions.extra[ApiConstants.silentSessionEndExtra] == true;

    final hasRefresh = await _tokenStorage.containsRefreshToken();
    if (!hasRefresh) {
      await _endSession(
        err.requestOptions,
        SessionEndReason.expired,
        silent: silent,
      );
      return handler.reject(_toUnauthorizedError(err));
    }

    final RetryToken? token;
    try {
      // Another request may already have rotated the tokens while this one
      // was in flight: then only the retry is left (one refresh serves all
      // concurrent requests).
      token = await _tokenRefresher.accessTokenFor(err.requestOptions);
    } on DioException catch (error) {
      if (!_endsSession(error)) {
        // A connection problem or a server failure is not the end of the
        // session: the tokens stay and the request fails with its error.
        return handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            response: error.response,
            type: error.type,
            error: error.error,
            stackTrace: error.stackTrace,
            message: error.message,
          ),
        );
      }
      // A pending deletion refuses the refresh: the session ends without
      // the "Sign in" dialog and the deletion state is shown instead.
      final answer = error.response?.toApiResponse();
      final deletion = answer == null ? null : _errors.accountStateOf(answer);
      final ended = await _endSession(
        err.requestOptions,
        _errors.sessionEndReasonOf(answer),
        silent: silent || deletion is AccountDeletionPendingReport,
      );
      // After the tokens are gone: the reload it starts must find a guest.
      if (ended && deletion is AccountDeletionPendingReport) {
        onAccountState?.call(deletion);
      }
      return handler.reject(_toUnauthorizedError(err));
    } on Object catch (error, stackTrace) {
      // A malformed answer or a storage failure is transient: the tokens
      // stay and the request fails with its original error.
      developer.log(
        'Token refresh failed',
        name: 'AuthInterceptor',
        error: error,
        stackTrace: stackTrace,
      );
      return handler.reject(err);
    }

    // The session is another account's now: the request keeps its answer.
    if (token == null) return handler.reject(err);

    try {
      final response = await _retry(err.requestOptions, token.accessToken);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        if (!isLastTry) {
          return _handleUnauthorized(retryError, handler, isLastTry: true);
        }
        // Right after a successful refresh: the session is over (for
        // example revoked in between). A token that was only read can have
        // expired, so its refusal says nothing about the session.
        if (token.renewed) {
          await _endSession(
            retryError.requestOptions,
            _errors.sessionEndReasonOf(retryError.response?.toApiResponse()),
            silent: silent,
          );
        }
      }
      // Any other failure is that request's own error.
      return handler.reject(retryError);
    }
  }

  /// Only a 401 or a 403 answer to the refresh ends the session. A connection
  /// problem, a timeout, a rate limit, a server failure or another 4xx does
  /// not.
  static bool _endsSession(DioException error) {
    final status = error.response?.statusCode;
    return status == 401 || status == 403;
  }

  /// Sends [original] again with [token].
  Future<Response<dynamic>> _retry(RequestOptions original, String token) {
    // A client of its own, without the auth interceptor: a request made
    // from inside this queued interceptor would wait for itself. The headers
    // of the original request travel with it.
    final retryDio = Dio(_dio.options)
      ..httpClientAdapter = _dio.httpClientAdapter;
    final data = original.data;
    return retryDio.request<dynamic>(
      original.path,
      // Dio sends a form only once: each sending needs a copy of its own.
      data: data is FormData ? data.clone() : data,
      queryParameters: original.queryParameters,
      cancelToken: original.cancelToken,
      onReceiveProgress: original.onReceiveProgress,
      onSendProgress: original.onSendProgress,
      options: Options(
        method: original.method,
        headers: {
          ...original.headers,
          ApiConstants.authorizationHeader:
              '${ApiConstants.bearerPrefix} $token',
        },
        responseType: original.responseType,
        contentType: original.contentType,
        extra: original.extra,
        followRedirects: original.followRedirects,
        listFormat: original.listFormat,
        maxRedirects: original.maxRedirects,
        receiveDataWhenStatusError: original.receiveDataWhenStatusError,
        receiveTimeout: original.receiveTimeout,
        requestEncoder: original.requestEncoder,
        responseDecoder: original.responseDecoder,
        sendTimeout: original.sendTimeout,
        validateStatus: original.validateStatus,
      ),
    );
  }

  /// Ends the session [request] was sent in, and reports it once: a request
  /// that comes back after the session was ended finds no token any more.
  /// Returns whether this call ended it.
  Future<bool> _endSession(
    RequestOptions request,
    SessionEndReason reason, {
    required bool silent,
  }) async {
    final ended = await _tokenRefresher.clear(request);
    if (ended && !silent) onUnauthorized?.call(reason);
    return ended;
  }

  DioException _toUnauthorizedError(DioException source) {
    final response =
        source.response ??
        Response(
          requestOptions: source.requestOptions,
          statusCode: 401,
          statusMessage: 'Unauthorized',
        );
    return DioException(
      requestOptions: source.requestOptions,
      response: response,
      type: DioExceptionType.badResponse,
    );
  }
}
