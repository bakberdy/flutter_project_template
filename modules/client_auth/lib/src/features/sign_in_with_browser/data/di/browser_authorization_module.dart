import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:injectable/injectable.dart';

@module
abstract class BrowserAuthorizationModule {
  @lazySingleton
  FlutterAppAuth get appAuth => const FlutterAppAuth();
}
