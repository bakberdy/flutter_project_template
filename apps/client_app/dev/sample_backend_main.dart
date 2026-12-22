import 'package:client_app/main.dart' as app;
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';

/// The app with a real Keycloak (`OIDC_ISSUER`) and sample data for every
/// other data source, until the product backend exists. A development tool,
/// never part of a release: see `docs/keycloak.md`.
Future<void> main() {
  if (!Env.oidc.isConfigured || !Env.isDevelopment) {
    throw StateError(
      'This entry point needs OIDC_ISSUER and a development build '
      '(docs/keycloak.md).',
    );
  }
  registerSampleBackend(sl);
  return app.main();
}
