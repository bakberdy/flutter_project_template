import 'package:brand/brand_config.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The Keycloak realm of the build: where people sign in and as which client.
@singleton
class KeycloakConfig {
  /// Checks the values of a build. Throws a [StateError] that says what is
  /// wrong: a missing value, or an unencrypted issuer outside development.
  factory KeycloakConfig({
    required String issuer,
    required String clientId,
    required String bundleId,
    required bool isDevelopment,
  }) {
    if (issuer.trim().isEmpty) {
      throw StateError(
        'OIDC_ISSUER is missing: the app signs people in through Keycloak '
        '(docs/keycloak.md).',
      );
    }
    final trimmed = issuer.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasAuthority) {
      throw StateError('OIDC_ISSUER is not an address: "$issuer".');
    }
    if (uri.scheme != 'https' && !(uri.scheme == 'http' && isDevelopment)) {
      throw StateError(
        'OIDC_ISSUER must use https: only a development build may use http.',
      );
    }
    if (clientId.trim().isEmpty) {
      throw StateError('OIDC_CLIENT_ID is missing.');
    }
    if (bundleId.trim().isEmpty) {
      throw StateError(
        'BRAND_BUNDLE_ID is missing: pass the brand file with '
        '--dart-define-from-file.',
      );
    }
    return KeycloakConfig._(
      issuer: trimmed,
      clientId: clientId.trim(),
      redirectUrl: '${bundleId.trim().toLowerCase()}:/oauth2redirect',
    );
  }

  KeycloakConfig._({
    required this.issuer,
    required this.clientId,
    required this.redirectUrl,
  });

  @factoryMethod
  factory KeycloakConfig.fromEnv() => KeycloakConfig(
    issuer: Env.oidc.issuer,
    clientId: Env.oidc.clientId,
    bundleId: BrandConfig.bundleId,
    isDevelopment: Env.isDevelopment,
  );

  /// The issuer of the realm, without a trailing slash.
  final String issuer;

  /// The public client of the app in the realm.
  final String clientId;

  /// Where the browser hands the person back to the app: the bundle id as the
  /// scheme (RFC 8252, section 7.1). The realm lists it among the redirect
  /// URIs of the client.
  final String redirectUrl;

  /// Whether the realm is reached over `http` (a local one).
  bool get allowsInsecureConnections => issuer.startsWith('http://');
}
