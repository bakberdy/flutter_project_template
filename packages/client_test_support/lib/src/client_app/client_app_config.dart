// The app config types live in client_auth's src/ (a generated API model).
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/app_update/data/api/app_config_api.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/session_end_http_adapter.dart';
import 'package:client_test_support/src/client_auth/fake_app_config_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

export 'package:client_auth/src/features/app_update/data/api/app_config_api.dart'
    show AppConfigMaintenance, AppConfigResponse, AppConfigVersionGate;

/// What the server says about the app version and maintenance
/// (`GET /v1/app-config`): [update] is `none`, `optional` or `mandatory`;
/// `null` means "no version gate".
AppConfigResponse appConfig({
  String? update,
  String latest = '1.4.0',
  String? storeUrl = 'https://apps.example/app',
  AppConfigMaintenance? maintenance,
}) => AppConfigResponse(
  versionGate: update == null
      ? null
      : AppConfigVersionGate(
          latestVersion: latest,
          minimumVersion: '1.0.0',
          update: update,
          storeUrl: storeUrl,
        ),
  maintenance: maintenance,
);

/// A maintenance window.
AppConfigMaintenance maintenanceWindow({
  required DateTime startsAt,
  required DateTime endsAt,
}) => AppConfigMaintenance(startsAt: startsAt, endsAt: endsAt);

/// What the config request answers from now on.
void setAppConfig(AppConfigResponse response) =>
    sl<FakeAppConfigRemoteDataSource>().response = response;

/// The server answers 503 to every request from now on and one protected
/// request is sent: the real interceptor reports the outage to the app (the
/// maintenance state shows when a window is known, BRQ-01 S9 step 5).
Future<void> answerServiceUnavailableThroughTheApp(WidgetTester tester) async {
  final adapter = SessionEndHttpAdapter('SERVICE_UNAVAILABLE', status: 503);
  for (final name in const ['protectedApiClient', 'publicApiClient']) {
    sl<ApiClient>(instanceName: name).createGeneratedClient<void>(
      (dio) => dio.httpClientAdapter = adapter,
    );
  }
  final protected = sl<ApiClient>(instanceName: 'protectedApiClient');
  await tester.runAsync(() async {
    await protected
        .createGeneratedClient<Future<void>>(
          (dio) => dio.get<Object?>('/v1/events').then((_) {}),
        )
        .catchError((Object _) {});
  });
  await settleApp(tester, seconds: 3);
}
