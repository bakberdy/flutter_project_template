import 'package:client_notifications/src/common/data/datasources/firebase_background_message_handler.dart';
import 'package:client_notifications/src/common/data/datasources/firebase_push_setup_data_source.dart';
import 'package:core/core.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:injectable/injectable.dart';

@module
abstract class FirebaseModule {
  /// Firebase of the project in the `FIREBASE_*` defines. It starts on the
  /// first use, and the container shares that one start, a failed one too.
  @gmsServices
  @lazySingleton
  Future<FirebaseApp> firebaseApp() async {
    final app = Firebase.apps.isEmpty
        ? await Firebase.initializeApp(
            options: FirebasePushSetupDataSourceImpl.optionsFromEnv(),
          )
        : Firebase.app();
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundMessageHandler);
    return app;
  }

  /// Built here because it asks for Firebase only when push needs it.
  @gmsServices
  @lazySingleton
  FirebasePushSetupDataSource pushSetup() => FirebasePushSetupDataSourceImpl(
    options: FirebasePushSetupDataSourceImpl.optionsFromEnv(),
    firebaseApp: () => sl.getAsync<FirebaseApp>(),
  );
}
