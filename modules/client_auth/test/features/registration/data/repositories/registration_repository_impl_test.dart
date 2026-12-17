import 'package:client_auth/src/features/registration/data/api/registration_api.dart';
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/repositories/registration_repository_impl.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:core/core.dart';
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
  final request = RequestOptions(path: '/v1/users/registration');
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

final _response = UserRegistrationResponse.fromJson(const {
  'user_id': '0b8c2c1e-0d1f-4f6e-9a39-2a1d1c3e4f50',
  'tokens': {
    'access_token': 'access',
    'refresh_token': 'refresh',
    'token_type': 'bearer',
    'access_expires_at': '2026-11-27T10:15:00Z',
    'refresh_expires_at': '2026-12-27T10:00:00Z',
  },
});

void main() {
  setUpAll(() {
    registerFallbackValue(
      UserRegistrationRequest.fromJson({
        'registration_token': 'r' * 32,
        'consents': {
          'c1_granted': true,
          'c5_granted': false,
          'documents': [
            {'document_type': 'terms_of_service', 'version': '1.0'},
          ],
        },
        'date_of_birth': '2000-01-01',
        'display_name': 'Name',
        'interest_ids': <String>[],
        'city_id': almaty.id,
        'device': {'platform': 'ios', 'device_label': null},
      }),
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

  RegistrationSubmission submission({bool c5Granted = false}) =>
      RegistrationSubmission(
        registrationToken: 'r' * 32,
        c5Granted: c5Granted,
        documents: currentDocuments.take(c5Granted ? 4 : 3).toList(),
        dateOfBirth: DateTime(2008, 3, 7),
        displayName: 'Aigerim',
        interestIds: [volleyball.id],
        cityId: almaty.id,
      );

  test('sends the contract request', () async {
    when(() => remote.register(any())).thenAnswer((_) async => _response);

    await repository.register(submission(c5Granted: true));

    final body =
        verify(() => remote.register(captureAny())).captured.single
            as UserRegistrationRequest;
    final json = body.toJson();
    expect(json['registration_token'], 'r' * 32);
    expect(json['date_of_birth'], '2008-03-07');
    expect(json['display_name'], 'Aigerim');
    expect(json['interest_ids'], [volleyball.id]);
    expect(json['city_id'], almaty.id);
    expect(body.consents.toJson(), {
      'c1_granted': true,
      'c5_granted': true,
      'documents': [
        {'document_type': 'terms_of_service', 'version': '1.0'},
        {'document_type': 'privacy_policy', 'version': '1.0'},
        {'document_type': 'personal_data_consent', 'version': '1.0'},
        {'document_type': 'consent_c5_marketing', 'version': '1.0'},
      ],
    });
    // The model only; never the hardware id.
    expect(body.device.deviceLabel, 'iPhone 15');
    expect(body.device.toJson().values, isNot(contains('hardware-id')));
  });

  test('stores the tokens, refresh first, and returns the user', () async {
    when(() => remote.register(any())).thenAnswer((_) async => _response);

    final result = await repository.register(submission());

    expect(
      result.getOrElse(() => throw StateError('failed')),
      '0b8c2c1e-0d1f-4f6e-9a39-2a1d1c3e4f50',
    );
    expect(calls, ['refresh', 'access']);
    verify(() => tokens.saveRefreshToken('refresh')).called(1);
    verify(() => tokens.saveAccessToken('access')).called(1);
  });

  test('a failed token write clears both and fails', () async {
    when(() => remote.register(any())).thenAnswer((_) async => _response);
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

    Future<UserRegistrationDevice> sentDevice() async {
      when(() => remote.register(any())).thenAnswer((_) async => _response);
      final result = await repository.register(submission());
      expect(result.isRight(), isTrue);
      return (verify(() => remote.register(captureAny())).captured.single
              as UserRegistrationRequest)
          .device;
    }

    test('sends the exact platform value', () async {
      model('Pixel 9');

      final device = await sentDevice();

      expect(device.toJson(), {
        'platform': 'android',
        'device_label': 'Pixel 9',
      });
    });

    test('truncates a long model by characters to 128', () async {
      // 130 emoji: each a surrogate pair, never split.
      model('😀' * 130);

      final label = (await sentDevice()).deviceLabel;

      expect(label, '😀' * 128);
    });

    test('a blank model sends no label', () async {
      model('   ');

      expect((await sentDevice()).deviceLabel, isNull);
    });

    test('a failing device lookup still registers, without a label', () async {
      when(deviceInfo.getDeviceInfo).thenThrow(Exception('no plugin'));

      final device = await sentDevice();

      expect(device.platform, ClientPlatform.android);
      expect(device.deviceLabel, isNull);
    });
  });

  final errors = <String, (int, Matcher)>{
    'REGISTRATION_TOKEN_INVALID': (410, isA<RegistrationTokenInvalidFailure>()),
    'UNDER_MINIMUM_AGE': (403, isA<UnderMinimumAgeFailure>()),
    'REGISTRATION_BLOCKED': (
      403,
      isA<RegistrationBlockedFailure>().having(
        (f) => f.retryAt,
        'retryAt',
        DateTime.utc(2026, 12, 27, 5),
      ),
    ),
    'DISPLAY_NAME_NOT_ALLOWED': (422, isA<DisplayNameNotAllowedFailure>()),
  };
  for (final MapEntry(key: code, value: (status, matcher)) in errors.entries) {
    test('maps $code by its error code', () async {
      when(() => remote.register(any())).thenThrow(
        _dioError(status, {
          'type': 'snackbar',
          'status_code': status,
          'error_code': code,
          'retry_at': '2026-12-27T05:00:00Z',
        }),
      );

      final result = await repository.register(submission());

      expect(result.fold((failure) => failure, (_) => null), matcher);
      verifyNever(() => tokens.saveAccessToken(any()));
    });
  }

  test('a response outside the contract is an invalid response', () async {
    when(() => remote.register(any())).thenThrow(TypeError());

    final result = await repository.register(submission());

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<InvalidResponseFailure>(),
    );
  });
}
