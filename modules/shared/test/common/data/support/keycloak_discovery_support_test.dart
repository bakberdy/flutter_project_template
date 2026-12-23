import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/stub_realm.dart';

void main() {
  late List<RealmRequest> requests;
  late RealmAnswer? document;
  late String origin;
  late KeycloakDiscoverySupport discovery;

  setUp(() async {
    requests = [];
    document = null;
    origin = await startStubRealm(
      requests: requests,
      discovery: () => document,
      answer: (_) => (status: 404, body: null),
    );
    discovery = KeycloakDiscoverySupport(
      KeycloakConfig(
        issuer: '$origin/realms/app',
        clientId: 'mobile-app',
        bundleId: 'com.example.app',
        isDevelopment: true,
      ),
      Dio(),
    );
  });

  test('reads the addresses of the realm', () async {
    final server = await discovery.server();

    final issuer = '$origin/realms/app';
    expect(server.tokenEndpoint, '$issuer/token');
    expect(server.authorizationEndpoint, '$issuer/authorize');
    expect(server.userinfoEndpoint, '$issuer/userinfo');
    expect(server.endSessionEndpoint, '$issuer/logout');
    expect(requests, hasLength(1));
  });

  test('keeps no copy: every operation reads them anew', () async {
    await discovery.server();
    await discovery.server();

    expect(requests, hasLength(2));
  });

  test('a failed read is tried again', () async {
    document = (status: 500, body: null);
    await expectLater(discovery.server(), throwsA(isA<DioException>()));

    document = null;
    await discovery.server();

    expect(requests, hasLength(2));
  });

  test('refuses a document of another issuer', () async {
    document = (
      status: 200,
      body: {
        'issuer': '$origin/realms/other',
        'authorization_endpoint': '$origin/authorize',
        'token_endpoint': '$origin/token',
        'userinfo_endpoint': '$origin/userinfo',
        'end_session_endpoint': '$origin/logout',
      },
    );

    await expectLater(discovery.server(), throwsFormatException);
  });
}
