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
  /// with the reason.
  final Future<void> Function(SessionEndReason reason)? onUnauthorized;

  /// Told when an answer shows the account is restricted or pending
  /// deletion: a refused operation of a restricted session, or a refresh
  /// refused for a pending deletion.
  final Future<void> Function(AccountStateReport report)? onAccountState;

  bool _isRefreshing = false;
  Future<void>? _refreshFuture;
  Future<void>? _unauthorizedFuture;
  bool _sessionInvalidated = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _tokenStorage.getAccessToken();
      if (token != null) {
        _sessionInvalidated = false;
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
      // switches to the restricted state. The request fails as before.
      final report = _errors.accountStateOf(refused.toApiResponse());
      if (report is AccountRestrictionReport) {
        await _reportAccountState(report);
      }
    }
    if (err.response?.statusCode != 401) return handler.next(err);

    final silent =
        err.requestOptions.extra[ApiConstants.silentSessionEndExtra] == true;

    final hasRefresh = await _tokenStorage.containsRefreshToken();
    if (!hasRefresh) {
      await _handleUnauthorized(SessionEndReason.expired, silent: silent);
      return handler.reject(_toUnauthorizedError(err));
    }

    try {
      // Another request may already have rotated the tokens while this one
      // was in flight: then only the retry is left (one refresh serves all
      // concurrent requests).
      if (!await _wasRefreshedSince(err.requestOptions)) {
        if (!_isRefreshing) {
          _isRefreshing = true;
          _refreshFuture = _tokenRefresher.refresh().whenComplete(
            () => _isRefreshing = false,
          );
        }
        await _refreshFuture;
      }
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
      if (deletion is AccountDeletionPendingReport) {
        await _reportAccountState(deletion);
      }
      await _handleUnauthorized(
        _errors.sessionEndReasonOf(answer),
        silent: silent || deletion is AccountDeletionPendingReport,
      );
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

    try {
      final response = await _retry(err.requestOptions);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        // Right after a successful refresh: the session is over (for
        // example revoked in between).
        await _handleUnauthorized(
          _errors.sessionEndReasonOf(retryError.response?.toApiResponse()),
          silent: silent,
        );
      }
      // Any other failure is that request's own error.
      return handler.reject(retryError);
    } on Object catch (_) {
      await _handleUnauthorized(SessionEndReason.expired, silent: silent);
      return handler.reject(_toUnauthorizedError(err));
    }
  }

  /// Only a 401 or a 403 answer to the refresh ends the session. A connection
  /// problem, a timeout, a rate limit, a server failure or another 4xx does
  /// not.
  static bool _endsSession(DioException error) {
    final status = error.response?.statusCode;
    return status == 401 || status == 403;
  }

  Future<void> _reportAccountState(AccountStateReport report) async {
    try {
      await onAccountState?.call(report);
    } on Object catch (error, stackTrace) {
      // A failing listener must not change the answer of the request.
      developer.log(
        'Account state report failed',
        name: 'AuthInterceptor',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Whether the access token stored now differs from the one [request]
  /// was sent with.
  Future<bool> _wasRefreshedSince(RequestOptions request) async {
    final sent = request.headers[ApiConstants.authorizationHeader];
    final current = await _tokenStorage.getAccessToken();
    return current != null && sent != '${ApiConstants.bearerPrefix} $current';
  }

  Future<Response<dynamic>> _retry(RequestOptions original) async {
    final token = await _tokenStorage.getAccessToken();
    if (token == null) throw Exception('No access token after refresh');

    // A client of its own, without the auth interceptor: a request made
    // from inside this queued interceptor would wait for itself, and the
    // retry happens once. The headers of the original request travel with
    // it.
    final retryDio = Dio(_dio.options)
      ..httpClientAdapter = _dio.httpClientAdapter;
    return retryDio.request<dynamic>(
      original.path,
      data: original.data,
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

  Future<void> _handleUnauthorized(
    SessionEndReason reason, {
    required bool silent,
  }) {
    if (_sessionInvalidated) {
      return Future<void>.value();
    }

    final activeCleanup = _unauthorizedFuture;
    if (activeCleanup != null) {
      return activeCleanup;
    }

    final cleanup = _clearUnauthorizedSession(reason, silent: silent);
    _sessionInvalidated = true;
    _unauthorizedFuture = cleanup;
    return cleanup.whenComplete(() {
      if (identical(_unauthorizedFuture, cleanup)) {
        _unauthorizedFuture = null;
      }
    });
  }

  Future<void> _clearUnauthorizedSession(
    SessionEndReason reason, {
    required bool silent,
  }) async {
    await _tokenStorage.clearTokens();
    if (!silent) await onUnauthorized?.call(reason);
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
