import 'package:client_test_support/src/client_app/session_end_http_adapter.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tells the running app the restriction of [viewer] as the server does: one
/// protected request is refused with 403 and the details of the restriction,
/// and the real interceptor reports them. The account answer itself carries
/// the status only.
Future<void> reportRestrictionThroughTheApp(
  WidgetTester tester,
  ClientViewer viewer,
) async {
  final dio = sl<ApiClient>(instanceName: 'protectedApiClient').dio;
  final adapter = dio.httpClientAdapter;
  dio.httpClientAdapter = SessionEndHttpAdapter(
    viewer.status == ClientAccountStatus.banned
        ? 'ACCOUNT_BANNED'
        : 'ACCOUNT_SUSPENDED',
    status: 403,
    details: {
      'statusReason': viewer.restrictionReason,
      'blockedUntil': viewer.blockedUntil?.toIso8601String(),
    },
  );
  await tester.runAsync(
    () => dio.post<Object?>('/refused').then((_) {}).catchError((Object _) {}),
  );
  dio.httpClientAdapter = adapter;
}
