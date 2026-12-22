import 'package:injectable/injectable.dart';

/// The registrations that sign people in through Keycloak. The app switches
/// them on when the build names a provider (`Env.oidc.isConfigured`).
const keycloakSignIn = Environment('keycloak');
