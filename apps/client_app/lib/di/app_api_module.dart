import 'package:client_preferences/client_preferences.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// What the app adds to the API layer of `core`.
@module
abstract class AppApiModule {
  /// What adds headers to every request of the app, in this order.
  @lazySingleton
  List<ApiRequestHeadersProvider> requestHeadersProviders(
    AcceptLanguageHeadersProvider language,
  ) => List.unmodifiable([language]);
}
