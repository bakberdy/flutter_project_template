import 'dart:convert';

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements SecureStorage {}

class _MockDeviceInfoService extends Mock implements DeviceInfoService {}

const _appInfo = AppInfo(
  appName: 'Example App',
  packageName: 'example.app',
  version: '1.4.0',
  buildNumber: '12',
  buildSignature: '',
  installerStore: null,
);

void main() {
  late _MockSecureStorage storage;
  late _MockDeviceInfoService deviceInfo;
  late Talker talker;
  String? stored;

  setUp(() {
    storage = _MockSecureStorage();
    deviceInfo = _MockDeviceInfoService();
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    stored = null;
    when(
      () => storage.read(key: ClientHeadersProvider.instanceStorageKey),
    ).thenAnswer((_) async => stored);
    when(
      () => storage.write(
        key: ClientHeadersProvider.instanceStorageKey,
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      stored = invocation.namedArguments[#value] as String;
    });
    when(deviceInfo.getAppInfo).thenAnswer((_) async => _appInfo);
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('creates one random instance value per install and keeps it', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final headers = await ClientHeadersProvider(
      storage,
      deviceInfo,
      talker,
    ).headers();

    final instance = headers[ClientHeadersProvider.instanceHeader] as String;
    expect(instance, hasLength(32));
    expect(instance, matches(RegExp(r'^[A-Za-z0-9]{32}$')));
    expect(stored, instance);
    expect(headers[ClientHeadersProvider.platformHeader], 'ios');
    expect(headers[ClientHeadersProvider.appVersionHeader], '1.4.0');

    // A new provider (next launch) reads the stored value.
    final again = await ClientHeadersProvider(
      storage,
      deviceInfo,
      talker,
    ).headers();
    expect(again[ClientHeadersProvider.instanceHeader], instance);
    verify(
      () => storage.write(
        key: ClientHeadersProvider.instanceStorageKey,
        value: any(named: 'value'),
      ),
    ).called(1);
  });

  test('reads storage once per provider', () async {
    stored = 'a' * 32;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final provider = ClientHeadersProvider(storage, deviceInfo, talker);

    await provider.headers();
    final headers = await provider.headers();

    expect(headers[ClientHeadersProvider.instanceHeader], 'a' * 32);
    expect(headers[ClientHeadersProvider.platformHeader], 'android');
    verify(
      () => storage.read(key: ClientHeadersProvider.instanceStorageKey),
    ).called(1);
  });

  test('omits the platform outside iOS, Android and web', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    final headers = await ClientHeadersProvider(
      storage,
      deviceInfo,
      talker,
    ).headers();

    expect(headers.containsKey(ClientHeadersProvider.platformHeader), isFalse);
  });

  test(
    'a storage failure falls back to a session value, never throws',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      var reads = 0;
      when(
        () => storage.read(key: ClientHeadersProvider.instanceStorageKey),
      ).thenAnswer((_) async {
        reads++;
        if (reads == 1) throw Exception('keychain locked');
        return stored;
      });
      final provider = ClientHeadersProvider(storage, deviceInfo, talker);

      final headers = await provider.headers();
      final again = await provider.headers();

      final instance = headers[ClientHeadersProvider.instanceHeader] as String;
      expect(instance, matches(RegExp(r'^[A-Za-z0-9]{32}$')));
      expect(again[ClientHeadersProvider.instanceHeader], instance);
      expect(headers[ClientHeadersProvider.appVersionHeader], '1.4.0');
    },
  );

  test('an app-info failure only drops the version header', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    when(deviceInfo.getAppInfo).thenThrow(StateError('no plugin'));

    final headers = await ClientHeadersProvider(
      storage,
      deviceInfo,
      talker,
    ).headers();

    expect(
      headers.containsKey(ClientHeadersProvider.appVersionHeader),
      isFalse,
    );
    expect(headers[ClientHeadersProvider.platformHeader], 'android');
  });

  test('sends only major.minor.patch of a suffixed version name', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    when(deviceInfo.getAppInfo).thenAnswer(
      (_) async => const AppInfo(
        appName: 'Example App',
        packageName: 'example.app.development',
        version: '0.1.1-development',
        buildNumber: '3',
        buildSignature: '',
        installerStore: null,
      ),
    );

    final headers = await ClientHeadersProvider(
      storage,
      deviceInfo,
      talker,
    ).headers();

    expect(headers[ClientHeadersProvider.appVersionHeader], '0.1.1');
  });

  test('contractAppVersion keeps the leading major.minor.patch', () {
    expect(ClientHeadersProvider.contractAppVersion('1.4.0'), '1.4.0');
    expect(ClientHeadersProvider.contractAppVersion('1.4.0-staging'), '1.4.0');
    expect(ClientHeadersProvider.contractAppVersion('10.20.30+7'), '10.20.30');
    expect(ClientHeadersProvider.contractAppVersion('1.4'), isNull);
    expect(ClientHeadersProvider.contractAppVersion('dev-1.4.0'), isNull);
    expect(ClientHeadersProvider.contractAppVersion(''), isNull);
  });

  group('ApiClientFactory', () {
    late _MockTokenStorage tokens;
    late _MockHttpClientAdapter adapter;

    setUpAll(() => registerFallbackValue(RequestOptions(path: '/')));

    setUp(() {
      tokens = _MockTokenStorage();
      adapter = _MockHttpClientAdapter();
      when(() => adapter.fetch(any(), any(), any())).thenAnswer(
        (_) async => ResponseBody.fromString(
          jsonEncode({'ok': true}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );
    });

    ApiClient client(ApiRequestHeadersProvider provider) {
      final factory = ApiClientFactory(tokenStorage: tokens, talker: talker)
        ..registerHeadersProvider(provider);
      return factory.createPublic(
        config: const ApiConfig(baseUrl: 'https://example.test'),
      )..createGeneratedClient((dio) => dio.httpClientAdapter = adapter);
    }

    test('requests carry the client headers', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

      await client(
        ClientHeadersProvider(storage, deviceInfo, talker),
      ).get<Map<String, dynamic>>('/v1/ping');

      final options =
          verify(() => adapter.fetch(captureAny(), any(), any()))
                  .captured
                  .single
              as RequestOptions;
      expect(
        options.headers[ClientHeadersProvider.instanceHeader],
        matches(RegExp(r'^[A-Za-z0-9]{32}$')),
      );
      expect(options.headers[ClientHeadersProvider.platformHeader], 'ios');
      expect(options.headers[ClientHeadersProvider.appVersionHeader], '1.4.0');
    });

    test('a throwing provider fails the request instead of hanging', () async {
      final provider = _MockHeadersProvider();
      when(provider.headers).thenThrow(StateError('broken'));

      await expectLater(
        client(provider)
            .get<Map<String, dynamic>>('/v1/ping')
            .timeout(const Duration(seconds: 2)),
        throwsA(isA<ApiException>()),
      );
      verifyNever(() => adapter.fetch(any(), any(), any()));
    });
  });
}

class _MockTokenStorage extends Mock implements TokenStorage {}

class _MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}
