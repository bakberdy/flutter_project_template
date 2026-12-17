import 'package:core/monitoring/analytics/product/product_analytics_item.dart';
import 'package:dio/dio.dart';

/// Sends one batch to `analytics_ingest_events`.
abstract interface class ProductAnalyticsSender {
  Future<void> send(List<ProductAnalyticsItem> items);
}

/// A sender that drops everything: development and tests.
final class NoopProductAnalyticsSender implements ProductAnalyticsSender {
  const NoopProductAnalyticsSender();

  @override
  Future<void> send(List<ProductAnalyticsItem> items) async {}
}

/// Posts to the app's own backend with a Dio of its own: no `Authorization`,
/// no `X-Client-Instance`, no cookies, so no request can be linked to a
/// person or an install (BRQ-14 R10, AC10). Only the platform, the app
/// version and the language travel as headers.
final class DioProductAnalyticsSender implements ProductAnalyticsSender {
  DioProductAnalyticsSender({
    required String baseUrl,
    String? platform,
    String? appVersion,
    String? language,
    Dio? dio,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: const Duration(seconds: 10),
               sendTimeout: const Duration(seconds: 10),
               receiveTimeout: const Duration(seconds: 10),
               headers: {
                 'X-Client-Platform': ?platform,
                 'X-App-Version': ?appVersion,
                 'Accept-Language': ?language,
               },
             ),
           );

  static const path = '/v1/analytics/events';

  final Dio _dio;

  @override
  Future<void> send(List<ProductAnalyticsItem> items) async {
    await _dio.post<void>(
      path,
      data: {'events': items.map((item) => item.toJson()).toList()},
    );
  }
}
