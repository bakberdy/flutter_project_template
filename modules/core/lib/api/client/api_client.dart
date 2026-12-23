import 'dart:async';

import 'package:core/api/client/api_config.dart';
import 'package:core/api/client/api_request_headers_provider.dart';
import 'package:core/api/errors/api_error_interpreter.dart';
import 'package:core/api/internal/api_report_interceptor.dart';
import 'package:core/api/internal/auth_interceptor.dart';
import 'package:core/api/internal/auth_token_refresher.dart';
import 'package:core/api/internal/extensions.dart';
import 'package:core/api/models/api_cancel_token.dart';
import 'package:core/api/models/api_form_data.dart';
import 'package:core/api/models/api_options.dart';
import 'package:core/api/models/api_progress_callback.dart';
import 'package:core/api/models/api_report.dart';
import 'package:core/api/models/api_response.dart';
import 'package:core/api/session/session_refresher.dart';
import 'package:core/api/storage/token_storage.dart';
import 'package:core/utils/constants/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:synchronized/synchronized.dart';
import 'package:talker/talker.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

part 'api_client_factory.dart';

class ApiClient {
  ApiClient._(this._dio);

  final Dio _dio;

  /// The Dio behind this client. Test support replaces its transport and makes
  /// raw calls through it; app code uses the methods of this class.
  Dio get dio => _dio;

  /// What this client reports from the moment it is listened to. Dio keeps
  /// the listener among its interceptors until the subscription is cancelled.
  Stream<ApiReport> get reports => Stream.multi((controller) {
    final listener = ApiReportInterceptor(controller.addSync);
    _dio.interceptors.add(listener);
    controller.onCancel = () => _dio.interceptors.remove(listener);
  });

  Future<ApiResponse<T>> get<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    ApiOptions? options,
    ApiCancelToken? cancelToken,
    ApiProgressCallback? onReceiveProgress,
  }) => _send(
    () => _dio.get<T>(
      path,
      data: _normalizeData(data),
      queryParameters: queryParameters,
      options: options?.toOptions(),
      cancelToken: cancelToken?.toCancelToken(),
      onReceiveProgress: onReceiveProgress,
    ),
  );

  Future<ApiResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    ApiOptions? options,
    ApiCancelToken? cancelToken,
    ApiProgressCallback? onSendProgress,
    ApiProgressCallback? onReceiveProgress,
  }) => _send(
    () => _dio.post<T>(
      path,
      data: _normalizeData(data),
      queryParameters: queryParameters,
      options: options?.toOptions(),
      cancelToken: cancelToken?.toCancelToken(),
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    ),
  );

  Future<ApiResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    ApiOptions? options,
    ApiCancelToken? cancelToken,
    ApiProgressCallback? onSendProgress,
    ApiProgressCallback? onReceiveProgress,
  }) => _send(
    () => _dio.put<T>(
      path,
      data: _normalizeData(data),
      queryParameters: queryParameters,
      options: options?.toOptions(),
      cancelToken: cancelToken?.toCancelToken(),
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    ),
  );

  Future<ApiResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    ApiOptions? options,
    ApiCancelToken? cancelToken,
    ApiProgressCallback? onSendProgress,
    ApiProgressCallback? onReceiveProgress,
  }) => _send(
    () => _dio.patch<T>(
      path,
      data: _normalizeData(data),
      queryParameters: queryParameters,
      options: options?.toOptions(),
      cancelToken: cancelToken?.toCancelToken(),
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    ),
  );

  Future<ApiResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    ApiOptions? options,
    ApiCancelToken? cancelToken,
  }) => _send(
    () => _dio.delete<T>(
      path,
      data: _normalizeData(data),
      queryParameters: queryParameters,
      options: options?.toOptions(),
      cancelToken: cancelToken?.toCancelToken(),
    ),
  );

  Future<ApiResponse<T>> head<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    ApiOptions? options,
    ApiCancelToken? cancelToken,
  }) => _send(
    () => _dio.head<T>(
      path,
      data: _normalizeData(data),
      queryParameters: queryParameters,
      options: options?.toOptions(),
      cancelToken: cancelToken?.toCancelToken(),
    ),
  );

  Future<ApiResponse<dynamic>> download(
    String urlPath,
    dynamic savePath, {
    ApiProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    ApiCancelToken? cancelToken,
    bool deleteOnError = true,
    Object? data,
    ApiOptions? options,
  }) async {
    final response = await _send(
      () => _dio.download(
        urlPath,
        savePath,
        onReceiveProgress: onReceiveProgress,
        queryParameters: queryParameters,
        cancelToken: cancelToken?.toCancelToken(),
        deleteOnError: deleteOnError,
        data: _normalizeData(data),
        options: options?.toOptions(),
      ),
    );
    return response;
  }

  Future<ApiResponse<T>> _send<T>(Future<Response<T>> Function() call) async {
    try {
      final response = await call();
      return response.toApiResponse();
    } on DioException catch (e) {
      throw e.toApiException();
    } catch (e) {
      rethrow;
    }
  }

  Object? _normalizeData(Object? data) {
    if (data is! ApiFormData) {
      return data;
    }

    return FormData.fromMap(
      data.toMap().map((key, value) {
        if (value is ApiMultipartFile) {
          final contentType = value.contentType;
          return MapEntry(
            key,
            MultipartFile.fromBytes(
              value.bytes,
              filename: value.filename,
              contentType: contentType == null
                  ? null
                  : DioMediaType.parse(contentType),
            ),
          );
        }
        return MapEntry(key, value);
      }),
    );
  }
}
