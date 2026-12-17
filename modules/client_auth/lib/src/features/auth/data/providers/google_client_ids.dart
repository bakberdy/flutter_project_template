import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The Google OAuth client ids of the build (`GOOGLE_IOS_CLIENT_ID`,
/// `GOOGLE_SERVER_CLIENT_ID`); a seam so the availability of Google sign-in
/// can be tested without build defines.
@injectable
class GoogleClientIds {
  const GoogleClientIds({required this.ios, required this.server});

  @factoryMethod
  factory GoogleClientIds.fromEnv() => GoogleClientIds(
    ios: Env.googleSignIn.iosClientId,
    server: Env.googleSignIn.serverClientId,
  );

  final String ios;
  final String server;
}
