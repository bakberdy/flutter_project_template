import 'package:core/api/models/api_report.dart';
import 'package:dio/dio.dart';

/// Hears what a client reports, for as long as it is in the interceptor list
/// of the client's Dio. It leaves requests and answers alone.
class ApiReportInterceptor extends Interceptor {
  ApiReportInterceptor(this.onReport);

  final void Function(ApiReport report) onReport;
}

extension ApiReportDioX on Dio {
  /// Tells [report] everyone who listens to this client now.
  void tell(ApiReport report) {
    final listeners = interceptors.whereType<ApiReportInterceptor>().toList();
    for (final listener in listeners) {
      listener.onReport(report);
    }
  }
}
