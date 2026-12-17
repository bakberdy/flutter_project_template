import 'dart:async';

import 'package:client_app/app/app.dart';
import 'package:client_app/app/first_frame_icons.dart';
import 'package:client_app/di/di.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() => AppErrorHandler.run(() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Parsed while the dependencies are set up; awaited before runApp so the
  // navigation and app bar icons show in the first frame.
  final iconsPrecached = DsIcons.precache(clientFirstFrameIcons);
  await configureDependencies();
  final appVersion = await sl<GetAppInfoUseCase>()(const NoParams()).then(
    (result) => result.fold(
      (_) => null,
      (info) => ClientHeadersProvider.contractAppVersion(info.version),
    ),
  );
  final productAnalytics = ProductAnalyticsProvider(
    DioProductAnalyticsSender(
      baseUrl: Env.api.url,
      platform: ClientHeadersProvider.clientPlatform,
      appVersion: appVersion,
    ),
  );
  WidgetsBinding.instance.addObserver(
    ProductAnalyticsFlusher(productAnalytics),
  );
  initializeCoreMonitoring(
    sl<Talker>(),
    enableAnalytics: Env.analytics.enabled,
    enableCrashlytics: Env.crashlytics.enabled,
    analyticsProviders: [productAnalytics],
  );

  unawaited(
    Analytics.track(const AnalyticsEvent(name: AnalyticsEventNames.appOpened)),
  );
  await iconsPrecached;
  runApp(const App());
});
