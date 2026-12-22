// ignore_for_file: use_setters_to_change_properties, document_ignores

part of 'api_client.dart';

class ApiClientFactory {
  ApiClientFactory({
    required this.tokenStorage,
    required this.talker,
    required this.refresher,
    required this.sessionLock,
    required this.errors,
  });

  final TokenStorage tokenStorage;
  final Talker talker;

  /// Rotates the tokens of a protected client.
  final SessionRefresher refresher;

  /// Keeps a renewal apart from everything else that replaces the tokens.
  final SessionLock sessionLock;

  /// Reads the error answers of the backend.
  final ApiErrorInterpreter errors;
  final List<ApiRequestHeadersProvider> _headersProviders = [];
  Future<void> Function(SessionEndReason reason)? _sessionEndHandler;
  Future<void> Function(AccountStateReport report)? _accountStateHandler;
  void Function()? _serviceUnavailableHandler;

  void registerHeadersProvider(ApiRequestHeadersProvider provider) {
    if (_headersProviders.any((item) => identical(item, provider))) {
      return;
    }
    _headersProviders.add(provider);
  }

  /// Called when the session ended, with the reason.
  void registerSessionEndHandler(
    Future<void> Function(SessionEndReason reason) handler,
  ) {
    _sessionEndHandler = handler;
  }

  void unregisterSessionEndHandler(
    Future<void> Function(SessionEndReason reason) handler,
  ) {
    if (identical(_sessionEndHandler, handler)) {
      _sessionEndHandler = null;
    }
  }

  /// Called when an answer shows the account is restricted or pending
  /// deletion.
  void registerAccountStateHandler(
    Future<void> Function(AccountStateReport report) handler,
  ) {
    _accountStateHandler = handler;
  }

  void unregisterAccountStateHandler(
    Future<void> Function(AccountStateReport report) handler,
  ) {
    if (identical(_accountStateHandler, handler)) {
      _accountStateHandler = null;
    }
  }

  /// Called when an answer shows the whole service is unavailable (see
  /// [ApiErrorInterpreter.isServiceUnavailable]), the signal of planned
  /// maintenance. The request still fails.
  void registerServiceUnavailableHandler(void Function() handler) {
    _serviceUnavailableHandler = handler;
  }

  void unregisterServiceUnavailableHandler(void Function() handler) {
    if (identical(_serviceUnavailableHandler, handler)) {
      _serviceUnavailableHandler = null;
    }
  }

  ApiClient createPublic({required ApiConfig config}) {
    return ApiClient._(_createDio(config: config));
  }

  ApiClient createProtected({required ApiConfig config}) {
    final dio = _createDio(config: config);
    final refreshDio = _createDio(config: config);
    dio.interceptors.add(
      AuthInterceptor(
        dio,
        AuthTokenRefresher(
          refreshDio,
          tokenStorage,
          refresher,
          lock: sessionLock,
          onAccountState: _notifyAccountState,
        ),
        tokenStorage,
        errors,
        onUnauthorized: _notifyUnauthorized,
        onAccountState: _notifyAccountState,
      ),
    );

    return ApiClient._(dio);
  }

  Future<void> _notifyAccountState(AccountStateReport report) async =>
      _accountStateHandler?.call(report);

  Future<void> _notifyUnauthorized(SessionEndReason reason) async {
    await _sessionEndHandler?.call(reason);
  }

  Dio _createDio({required ApiConfig config}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        sendTimeout: config.sendTimeout,
        headers: config.defaultHeaders,
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            for (final provider in _headersProviders) {
              options.headers.addAll(await provider.headers());
            }
          } on Object catch (error, stackTrace) {
            // A failing provider must fail the request, never leave it
            // waiting.
            talker.handle(error, stackTrace, 'Request headers failed');
            handler.reject(
              DioException(
                requestOptions: options,
                error: error,
                stackTrace: stackTrace,
              ),
            );
            return;
          }
          handler.next(options);
        },
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          final response = error.response;
          if (response != null &&
              errors.isServiceUnavailable(response.toApiResponse())) {
            _serviceUnavailableHandler?.call();
          }
          handler.next(error);
        },
      ),
    );
    dio.interceptors.add(
      TalkerDioLogger(
        talker: talker,
        settings: const TalkerDioLoggerSettings(
          hiddenHeaders: {'authorization'},
          printRequestHeaders: true,
          printResponseTime: true,
          requestFilter: _logsRequest,
          responseFilter: _logsResponse,
        ),
      ),
    );

    return dio;
  }

  /// Secrets stay out of the log (`ApiConstants.sensitiveRequestExtra`).
  static bool _logsRequest(RequestOptions options) =>
      options.extra[ApiConstants.sensitiveRequestExtra] != true;

  static bool _logsResponse(Response<dynamic> response) =>
      _logsRequest(response.requestOptions);
}
