import 'dart:async';

import 'package:client_app/app/app.dart';
import 'package:client_app/app/first_frame_icons.dart';
import 'package:client_app/di/di.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

Future<void> main() => AppErrorHandler.run(() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Parsed while the dependencies are set up; awaited before runApp so the
  // navigation and app bar icons show in the first frame.
  final iconsPrecached = DsIcons.precache(clientFirstFrameIcons);
  await configureDependencies();
  initializeCoreMonitoring(sl<Talker>());

  unawaited(
    Analytics.track(const AnalyticsEvent(name: AnalyticsEventNames.appOpened)),
  );
  // Before the first route is decided; a storage failure counts as no user.
  final saved = await sl<LoadSavedUserUseCase>()(const NoParams());
  await iconsPrecached;
  runApp(App(savedUser: saved.getOrElse(() => null)));
});
