import 'package:client_notifications/src/common/data/datasources/firebase_push_setup_data_source.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Receives a push while the app is in the background or not running, in an
/// isolate of its own (Firebase Cloud Messaging). The system shows a push
/// that has a notification part by itself, and a tap reaches
/// `PushRepository.openedMessages` or `initialMessage`; this handler only
/// starts Firebase, which the isolate needs before it uses any Firebase
/// service. Handle data-only messages here.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundMessageHandler(RemoteMessage message) async {
  final options = FirebasePushSetupDataSourceImpl.optionsFromEnv();
  if (options == null || Firebase.apps.isNotEmpty) return;
  await Firebase.initializeApp(options: options);
}
