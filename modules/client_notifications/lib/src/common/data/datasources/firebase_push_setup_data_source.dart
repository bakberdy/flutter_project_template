import 'package:core/core.dart';
import 'package:firebase_core/firebase_core.dart';

abstract interface class FirebasePushSetupDataSource {
  /// Starts Firebase and registers the background message handler, unless
  /// that is done. False when the project is not configured or Firebase
  /// cannot start; it never throws.
  Future<bool> start();
}

/// Starts Firebase for push in a `gms` build from the `FIREBASE_*` defines
/// (`Env.firebase`); nothing reads `google-services.json` or
/// `GoogleService-Info.plist`.
class FirebasePushSetupDataSourceImpl implements FirebasePushSetupDataSource {
  const FirebasePushSetupDataSourceImpl({
    required this._options,
    required this._firebaseApp,
  });

  /// The project of this platform, or null when one of its values is empty
  /// (push then stays unavailable).
  final FirebaseOptions? _options;

  /// Firebase from the container, which starts it on the first call only.
  final Future<FirebaseApp> Function() _firebaseApp;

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
    if (_options == null) return false;
    try {
      await _firebaseApp();
      return true;
    } on Object {
      return false;
    }
  }
}
