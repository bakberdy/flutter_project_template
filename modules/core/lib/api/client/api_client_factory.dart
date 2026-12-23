part of 'api_client.dart';

class ApiClientFactory {
  ApiClientFactory({
    required this.tokenStorage,
    required this.talker,
    required this.refresher,
    required this.sessionLock,
    required this.errors,
    required this.headersProviders,
  });

  final TokenStorage tokenStorage;
  final Talker talker;

  /// Rotates the tokens of a protected client.
  final SessionRefresher refresher;

  /// Keeps a renewal apart from everything else that replaces the tokens.
  final Lock sessionLock;

  /// Reads the error answers of the backend.
  final ApiErrorInterpreter errors;

  /// Read when a request starts: what adds headers to it.
  final List<ApiRequestHeadersProvider> Function() headersProviders;

  ApiClient createPublic({required ApiConfig config}) {
    final dio = _createDio(config: config);
    _configure(dio, tell: dio.tell);
    return ApiClient._(dio);
  }

  ApiClient createProtected({required ApiConfig config}) {
    final dio = _createDio(config: config);
    final refreshDio = _createDio(config: config);
    // Who listens to the client also hears what its renewals report.
    _configure(dio, tell: dio.tell);
    _configure(refreshDio, tell: dio.tell);
    dio.interceptors.add(
      AuthInterceptor(
        dio,
        AuthTokenRefresher(
          refreshDio,
          tokenStorage,
          refresher,
          lock: sessionLock,
          onAccountState: (report) => dio.tell(AccountStateApiReport(report)),
        ),
        tokenStorage,
        errors,
        onUnauthorized: (reason) => dio.tell(SessionEndedReport(reason)),
        onAccountState: (report) => dio.tell(AccountStateApiReport(report)),
      ),
    );

    return ApiClient._(dio);
  }

  static Dio _createDio({required ApiConfig config}) => Dio(
    BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      sendTimeout: config.sendTimeout,
      headers: config.defaultHeaders,
    ),
  );

  void _configure(Dio dio, {required void Function(ApiReport report) tell}) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            for (final provider in headersProviders()) {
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
            tell(const ServiceUnavailableReport());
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
  }

  /// Secrets stay out of the log (`ApiConstants.sensitiveRequestExtra`).
  static bool _logsRequest(RequestOptions options) =>
      options.extra[ApiConstants.sensitiveRequestExtra] != true;

  static bool _logsResponse(Response<dynamic> response) =>
      _logsRequest(response.requestOptions);
}
