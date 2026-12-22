import 'package:client_notifications/src/common/data/datasources/firebase_background_message_handler.dart';
import 'package:core/core.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:injectable/injectable.dart';

abstract interface class FirebasePushSetupDataSource {
  /// Starts Firebase and registers the background message handler. False
  /// when the project is not configured or Firebase cannot start; it never
  /// throws.
  Future<bool> start();
}

/// Starts Firebase for push in a `gms` build, once, from the `FIREBASE_*`
/// defines (`Env.firebase`); nothing reads `google-services.json` or
/// `GoogleService-Info.plist`.
@gmsServices
@LazySingleton(as: FirebasePushSetupDataSource)
class FirebasePushSetupDataSourceImpl implements FirebasePushSetupDataSource {
  FirebasePushSetupDataSourceImpl(this.options);

  @factoryMethod
  factory FirebasePushSetupDataSourceImpl.fromEnv() =>
      FirebasePushSetupDataSourceImpl(optionsFromEnv());

  /// The project of this platform, or null when one of its values is empty
  /// (push then stays unavailable).
  final FirebaseOptions? options;

  /// The Firebase project of the platform this build runs on, from
  /// `Env.firebase`; null off iOS and Android or while a value it needs is
  /// empty.
  static FirebaseOptions? optionsFromEnv() {
    const env = Env.firebase;
    final appId = switch (ClientPlatform.name) {
      'ios' => env.iosAppId,
      'android' => env.androidAppId,
      _ => '',
    };
    final values = [env.apiKey, env.projectId, env.messagingSenderId, appId];
    if (values.any((value) => value.isEmpty)) return null;
    return FirebaseOptions(
      apiKey: env.apiKey,
      appId: appId,
      messagingSenderId: env.messagingSenderId,
      projectId: env.projectId,
    );
  }

  @override
  Future<bool> start() async {
    final options = this.options;
    if (options == null) return false;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: options);
      }
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundMessageHandler);
      return true;
    } on Object {
      return false;
    }
  }
}
