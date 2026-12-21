import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/models/consent_grant_model/consent_grant_model.dart';
import 'package:client_auth/src/features/registration/data/models/registration_result_model/registration_result_model.dart';
import 'package:client_auth/src/features/registration/data/repositories/registration_repository_impl.dart';
import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/failures/consent_required_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/document_version_not_current_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../support/registration_harness.dart';

class _MockRemote extends Mock implements RegistrationRemoteDataSource {}

class _MockTokenStorage extends Mock implements TokenStorage {}

class _MockDeviceInfo extends Mock implements DeviceInfoService {}

const _appInfo = AppInfo(
  appName: 'Example App',
  packageName: 'example.app',
  version: '1.0.0',
  buildNumber: '1',
  buildSignature: '',
  installerStore: null,
);

DioException _dioError(int status, Map<String, dynamic> details) {
  final request = RequestOptions(path: '/users');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: {'message': 'Localized', 'code': status, 'details': details},
    ),
  );
}

const _userId = '0b8c2c1e-0d1f-4f6e-9a39-2a1d1c3e4f50';

const _response = RegistrationResultModel(
  userId: _userId,
  tokens: SessionTokensModel(accessToken: 'access', refreshToken: 'refresh'),
);

void main() {
  setUp(useSampleApiErrors);
  setUpAll(() {
    registerFallbackValue(
      const DeviceDescriptionModel(platform: DevicePlatform.ios),
    );
  });

  late _MockRemote remote;
  late _MockTokenStorage tokens;
  late _MockDeviceInfo deviceInfo;
  late RegistrationRepositoryImpl repository;
  final calls = <String>[];

  setUp(() {
    calls.clear();
    remote = _MockRemote();
    tokens = _MockTokenStorage();
    deviceInfo = _MockDeviceInfo();
    repository = RegistrationRepositoryImpl(remote, tokens, deviceInfo);
    when(() => tokens.saveAccessToken(any())).thenAnswer((_) async {
      calls.add('access');
    });
    when(() => tokens.saveRefreshToken(any())).thenAnswer((_) async {
      calls.add('refresh');
    });
    when(tokens.clearTokens).thenAnswer((_) async => calls.add('clear'));
    when(deviceInfo.getDeviceInfo).thenAnswer(
      (_) async => const AppDeviceInfo(
        deviceId: 'hardware-id',
        os: 'ios',
        osVersion: '18',
        model: 'iPhone 15',
        appInfo: _appInfo,
      ),
    );
  });

  RegistrationSubmission submission({bool withNews = false}) =>
      RegistrationSubmission(
        registrationToken: 'r' * 32,
        consents: currentConsents.take(withNews ? 3 : 2).toList(),
        displayName: 'Aigerim',
      );

  void stubRegister(Future<RegistrationResultModel> Function() answer) => when(
    () => remote.register(
      registrationToken: any(named: 'registrationToken'),
      displayName: any(named: 'displayName'),
      consents: any(named: 'consents'),
      device: any(named: 'device'),
    ),
  ).thenAnswer((_) => answer());

  void stubFails(Object error) => when(
    () => remote.register(
      registrationToken: any(named: 'registrationToken'),
      displayName: any(named: 'displayName'),
      consents: any(named: 'consents'),
      device: any(named: 'device'),
    ),
  ).thenThrow(error);

  test('sends the name, the token and a grant per consent', () async {
    stubRegister(() async => _response);

    await repository.register(submission(withNews: true));

    final captured = verify(
      () => remote.register(
        registrationToken: 'r' * 32,
        displayName: 'Aigerim',
        consents: captureAny(named: 'consents'),
        device: captureAny(named: 'device'),
      ),
    ).captured;
    expect(captured[0], const [
      ConsentGrantModel(id: 'terms', version: '1.0'),
      ConsentGrantModel(id: 'privacy', version: '1.0'),
      ConsentGrantModel(id: 'news', version: '1.0'),
    ]);
    // The model only; never the hardware id.
    final device = captured[1] as DeviceDescriptionModel;
    expect(device.label, 'iPhone 15');
    expect(device.props, isNot(contains('hardware-id')));
  });

  test('stores the tokens, refresh first, and returns the user', () async {
    stubRegister(() async => _response);

    final result = await repository.register(submission());

    expect(result.getOrElse(() => throw StateError('failed')), _userId);
    expect(calls, ['refresh', 'access']);
    verify(() => tokens.saveRefreshToken('refresh')).called(1);
    verify(() => tokens.saveAccessToken('access')).called(1);
  });

  test('a failed token write clears both and fails', () async {
    stubRegister(() async => _response);
    when(() => tokens.saveAccessToken(any())).thenThrow(Exception('disk'));

    final result = await repository.register(submission());

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<RegistrationSessionNotSavedFailure>(),
    );
    expect(calls, ['refresh', 'clear']);
  });

  group('device', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    void model(String model) => when(deviceInfo.getDeviceInfo).thenAnswer(
      (_) async => AppDeviceInfo(
        deviceId: 'hardware-id',
        os: 'android',
        osVersion: '15',
        model: model,
        appInfo: _appInfo,
      ),
    );

    Future<DeviceDescriptionModel> sentDevice() async {
      stubRegister(() async => _response);
      final result = await repository.register(submission());
      expect(result.isRight(), isTrue);
      return verify(
            () => remote.register(
              registrationToken: any(named: 'registrationToken'),
              displayName: any(named: 'displayName'),
              consents: any(named: 'consents'),
              device: captureAny(named: 'device'),
            ),
          ).captured.single
          as DeviceDescriptionModel;
    }

    test('sends the exact platform value', () async {
      model('Pixel 9');

      final device = await sentDevice();

      expect(
        device,
        const DeviceDescriptionModel(
          platform: DevicePlatform.android,
          label: 'Pixel 9',
        ),
      );
    });

    test('truncates a long model by characters to 128', () async {
      // 130 emoji: each a surrogate pair, never split.
      model('😀' * 130);

      final label = (await sentDevice()).label;

      expect(label, '😀' * 128);
    });

    test('a blank model sends no label', () async {
      model('   ');

      expect((await sentDevice()).label, isNull);
    });

    test('a failing device lookup still registers, without a label', () async {
      when(deviceInfo.getDeviceInfo).thenThrow(Exception('no plugin'));

      final device = await sentDevice();

      expect(device.platform, DevicePlatform.android);
      expect(device.label, isNull);
    });
  });

  final errors = <String, (int, Matcher)>{
    'REGISTRATION_TOKEN_INVALID': (410, isA<RegistrationTokenInvalidFailure>()),
    'DISPLAY_NAME_NOT_ALLOWED': (422, isA<DisplayNameNotAllowedFailure>()),
  };
  for (final MapEntry(key: code, value: (status, matcher)) in errors.entries) {
    test('maps $code by its error code', () async {
      stubFails(
        _dioError(status, {
          'type': 'snackbar',
          'statusCode': status,
          'errorCode': code,
          'retry_at': '2026-12-27T05:00:00Z',
        }),
      );

      final result = await repository.register(submission());

      expect(result.fold((failure) => failure, (_) => null), matcher);
      verifyNever(() => tokens.saveAccessToken(any()));
    });
  }

  test('a response outside the contract is an invalid response', () async {
    stubFails(TypeError());

    final result = await repository.register(submission());

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<InvalidResponseFailure>(),
    );
  });

  group('on the sample data source', () {
    late SampleAccounts accounts;
    late SampleConsentCatalog catalog;
    late SampleRegistrationDataSource sample;
    late RegistrationRepositoryImpl onSample;

    setUp(() {
      accounts = SampleAccounts(SampleWorld());
      catalog = SampleConsentCatalog();
      sample = SampleRegistrationDataSource(accounts, catalog);
      onSample = RegistrationRepositoryImpl(sample, tokens, deviceInfo);
    });

    List<ConsentDocument> consentsOf({
      String? version,
      bool required = true,
      bool news = false,
    }) => [
      for (final consent in catalog.consents)
        if (consent.isRequired ? required : news)
          ConsentDocument(
            id: consent.id,
            title: consent.titles['en'] ?? consent.id,
            version: version ?? catalog.currentVersion,
            isRequired: consent.isRequired,
          ),
    ];

    RegistrationSubmission sampleSubmission({
      String? token,
      String name = 'Aigerim',
      List<ConsentDocument>? consents,
    }) => RegistrationSubmission(
      registrationToken: token ?? accounts.issueToken(phone: '+15551234567'),
      consents: consents ?? consentsOf(),
      displayName: name,
    );

    Failure? failureOf(Either<Failure, String> result) =>
        result.fold((failure) => failure, (_) => null);

    test('creates the account, signs it in and stores the tokens', () async {
      final result = await onSample.register(sampleSubmission());

      expect(result.isRight(), isTrue);
      expect(accounts.current?.displayName, 'Aigerim');
      expect(sample.registrations.single.consents.map((g) => g.id), [
        SampleConsentCatalog.terms,
        SampleConsentCatalog.privacy,
      ]);
      verify(() => tokens.saveRefreshToken('sample-refresh-token')).called(1);
    });

    test('a token is used once', () async {
      final submission = sampleSubmission();
      await onSample.register(submission);

      final again = await onSample.register(submission);

      expect(failureOf(again), isA<RegistrationTokenInvalidFailure>());
    });

    test('a missing required consent is refused', () async {
      final result = await onSample.register(
        sampleSubmission(consents: consentsOf().take(1).toList()),
      );

      expect(failureOf(result), isA<ConsentRequiredFailure>());
    });

    test('an outdated consent version is refused', () async {
      final result = await onSample.register(
        sampleSubmission(consents: consentsOf(version: '0.9')),
      );

      expect(failureOf(result), isA<DocumentVersionNotCurrentFailure>());
    });

    test('a too short or a refused name is refused', () async {
      final short = await onSample.register(sampleSubmission(name: 'A'));
      final refused = await onSample.register(sampleSubmission(name: 'Admin'));

      expect(failureOf(short), isA<DisplayNameInvalidFailure>());
      expect(failureOf(refused), isA<DisplayNameNotAllowedFailure>());
    });

    test('a catalog without required consents asks for none', () async {
      catalog.consents = const [];

      final result = await onSample.register(
        sampleSubmission(consents: const []),
      );

      expect(result.isRight(), isTrue);
    });
  });
}
