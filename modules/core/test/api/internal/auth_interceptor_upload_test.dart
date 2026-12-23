import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/posting_session_refresher.dart';
import '../../support/sample_api_error_interpreter.dart';

void main() {
  for (final (refusals, times) in [(1, 'once'), (2, 'twice')]) {
    test('an upload whose access token has expired $times is sent again with '
        'the whole form', () async {
      var accessToken = 'expired-access';
      final tokenStorage = _MockTokenStorage();
      when(tokenStorage.getAccessToken).thenAnswer((_) async => accessToken);
      when(tokenStorage.getRefreshToken).thenAnswer((_) async => 'refresh');
      when(tokenStorage.containsRefreshToken).thenAnswer((_) async => true);
      when(() => tokenStorage.saveRefreshToken(any())).thenAnswer((_) async {});
      when(() => tokenStorage.saveAccessToken(any())).thenAnswer((call) async {
        accessToken = call.positionalArguments.first as String;
      });
      var renewals = 0;
      final tokens = <String?>[];
      final forms = <({String? contentType, String body})>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        final body = await utf8.decodeStream(request);
        request.response.headers.contentType = ContentType.json;
        if (request.uri.path == '/session/refresh') {
          renewals++;
          request.response.write(
            jsonEncode({
              'accessToken': 'access-$renewals',
              'refreshToken': 'refresh-$renewals',
            }),
          );
        } else {
          tokens.add(request.headers.value('authorization'));
          forms.add((
            contentType: request.headers.value('content-type'),
            body: body,
          ));
          request.response.statusCode = tokens.length > refusals ? 200 : 401;
        }
        await request.response.close();
      });
      final client =
          ApiClientFactory(
            tokenStorage: tokenStorage,
            talker: Talker(settings: TalkerSettings(enabled: false)),
            refresher: const PostingSessionRefresher(),
            sessionLock: Lock(),
            errors: const SampleApiErrorInterpreter(),
            headersProviders: () => const [],
          ).createProtected(
            config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
          );

      final response = await client.post<void>(
        '/media',
        data: ApiFormData(
          fields: const {'kind': 'avatar'},
          files: {
            'file': ApiMultipartFile(
              bytes: utf8.encode('the bytes of the picture'),
              filename: 'picture.png',
            ),
          },
        ),
      );

      expect(response.statusCode, 200);
      expect(tokens, [
        'Bearer expired-access',
        for (var renewal = 1; renewal <= refusals; renewal++)
          'Bearer access-$renewal',
      ]);
      expect(forms.toSet(), hasLength(1), reason: 'the same form each time');
      expect(forms.first.body, contains('avatar'));
      expect(forms.first.body, contains('filename="picture.png"'));
      expect(forms.first.body, contains('the bytes of the picture'));
    });
  }
}

class _MockTokenStorage extends Mock implements TokenStorage {}
