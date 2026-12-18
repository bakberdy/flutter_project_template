// The app config types live in client_auth's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/app_update/data/datasources/sample_app_config_data_source.dart';
import 'package:client_auth/src/features/app_update/data/models/app_config_model.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/session_end_http_adapter.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

export 'package:client_auth/src/features/app_update/data/models/app_config_model.dart'
    show AppConfigModel, MaintenanceModel, UpdatePolicy, VersionGateModel;

/// What the configuration says about the app version and maintenance:
/// [update] is `none`, `optional` or `mandatory`; `null` means "no version
/// gate".
AppConfigModel appConfig({
  String? update,
  String latest = '1.4.0',
  String? storeUrl = 'https://apps.example/app',
  MaintenanceModel? maintenance,
}) => AppConfigModel(
  versionGate: update == null
      ? null
      : VersionGateModel(
          update: switch (update) {
            'optional' => UpdatePolicy.optional,
            'mandatory' => UpdatePolicy.required,
            _ => UpdatePolicy.none,
          },
          latestVersion: latest,
          storeUrl: storeUrl,
        ),
  maintenance: maintenance,
);

/// A maintenance window.
MaintenanceModel maintenanceWindow({
  required DateTime startsAt,
  required DateTime endsAt,
}) => MaintenanceModel(startsAt: startsAt, endsAt: endsAt);

/// What the config request answers from now on.
void setAppConfig(AppConfigModel config) =>
    sl<SampleAppConfigDataSource>().config = config;

/// The server answers 503 to every request from now on and one protected
/// request is sent: the real interceptor reports the outage to the app.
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
