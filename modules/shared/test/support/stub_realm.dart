import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A request the stub realm received. `form` is the body of a form-encoded
/// request.
typedef RealmRequest = ({
  String method,
  String path,
  String? contentType,
  String? authorization,
  Map<String, String> form,
});

/// An answer of the stub realm: a status and a JSON body.
typedef RealmAnswer = ({int status, Map<String, Object?>? body});

/// Starts a server on the loopback address that answers like a Keycloak realm
/// and closes it after the test. It serves the discovery document of the realm
/// `app` unless [discovery] answers something else; [answer] answers every
/// other path. What it was asked goes into [requests].
///
/// Returns its origin; the issuer of the realm is `<origin>/realms/app`.
Future<String> startStubRealm({
  required List<RealmRequest> requests,
  required RealmAnswer Function(RealmRequest request) answer,
  RealmAnswer? Function()? discovery,
}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  final origin = 'http://127.0.0.1:${server.port}';
  final issuer = '$origin/realms/app';
  server.listen((request) async {
    final body = await utf8.decodeStream(request);
    final contentType = request.headers.contentType?.mimeType;
    final received = (
      method: request.method,
      path: request.uri.path,
      contentType: contentType,
      authorization: request.headers.value(HttpHeaders.authorizationHeader),
      form: contentType == 'application/x-www-form-urlencoded'
          ? Uri.splitQueryString(body)
          : const <String, String>{},
    );
    requests.add(received);
    final reply =
        request.uri.path == '/realms/app/.well-known/openid-configuration'
        ? discovery?.call() ??
              (
                status: 200,
                body: <String, Object?>{
                  'issuer': issuer,
                  'authorization_endpoint': '$issuer/authorize',
                  'token_endpoint': '$issuer/token',
                  'userinfo_endpoint': '$issuer/userinfo',
                  'end_session_endpoint': '$issuer/logout',
                },
              )
        : answer(received);
    request.response.statusCode = reply.status;
    if (reply.body case final json?) {
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(json));
    }
    await request.response.close();
  });
  return origin;
}
