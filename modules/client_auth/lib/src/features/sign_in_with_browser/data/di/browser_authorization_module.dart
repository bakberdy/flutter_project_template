import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@module
abstract class BrowserAuthorizationModule {
  @keycloakSignIn
  @lazySingleton
  FlutterAppAuth get appAuth => const FlutterAppAuth();
}
