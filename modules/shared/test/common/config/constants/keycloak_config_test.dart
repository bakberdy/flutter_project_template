import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  KeycloakConfig config({
    String issuer = 'https://id.example.com/realms/app',
    String clientId = 'mobile-app',
    String bundleId = 'com.example.App',
    bool isDevelopment = false,
  }) => KeycloakConfig(
    issuer: issuer,
    clientId: clientId,
    bundleId: bundleId,
    isDevelopment: isDevelopment,
  );

  test('the redirect address is the bundle id in lower case', () {
    expect(config().redirectUrl, 'com.example.app:/oauth2redirect');
  });

  test('a trailing slash of the issuer is dropped', () {
    expect(
      config(issuer: 'https://id.example.com/realms/app//').issuer,
      'https://id.example.com/realms/app',
    );
  });

  test('plain HTTP is allowed in a development build only', () {
    expect(
      config(
        issuer: 'http://localhost:8180/realms/app',
        isDevelopment: true,
      ).allowsInsecureConnections,
      isTrue,
    );
    expect(config().allowsInsecureConnections, isFalse);
    expect(
      () => config(issuer: 'http://id.example.com/realms/app'),
      throwsStateError,
    );
  });

  test('a setup that cannot work stops the app', () {
    expect(() => config(issuer: 'id.example.com'), throwsStateError);
    expect(() => config(issuer: ''), throwsStateError);
    expect(() => config(clientId: ''), throwsStateError);
    expect(() => config(bundleId: ''), throwsStateError);
  });
}
