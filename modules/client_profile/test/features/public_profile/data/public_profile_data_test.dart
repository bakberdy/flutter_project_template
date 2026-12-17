import 'dart:io';

import 'package:client_profile/src/features/public_profile/data/api/public_profile_api.dart';
import 'package:client_profile/src/features/public_profile/data/datasources/public_profile_remote_data_source.dart';
import 'package:client_profile/src/features/public_profile/data/mappers/public_profile_mapper.dart';
import 'package:client_profile/src/features/public_profile/data/repositories/public_profile_repository_impl.dart';
import 'package:client_profile/src/features/public_profile/domain/failures/profile_not_available_failure.dart';
import 'package:client_profile/src/features/public_profile/domain/failures/user_deleted_failure.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/public_profile_fixtures.dart';

class _MockRemote extends Mock implements PublicProfileRemoteDataSource {}

UserPublicProfileResponse _decode(Map<String, Object?> json) =>
    UserPublicProfileResponse.fromJson(json);

DioException _status(
  int status,
  String errorCode, {
  String path = '/v1/users/u-2',
}) {
  final request = RequestOptions(path: path);
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: status,
      data: {
        'message': 'No profile',
        'code': status,
        'details': {'status_code': status, 'error_code': errorCode},
      },
    ),
  );
}

void main() {
  group('mapper', () {
    test('maps a person with no events: zeros, no reputation', () {
      final profile = _decode(publicJson()).toEntity();

      expect(profile, publicProfile());
      expect(profile.reputation, isNull);
    });

    test('accepts unknown keys and drops what it does not read', () {
      final json = publicJson()
        ..['a_later_field'] = {'x': 1}
        ..['reliability'] = {'percent': 99}
        ..['phone'] = '+77001112233';

      expect(_decode(json).toEntity(), publicProfile());
    });

    test('maps images, the Commercial flag and the reputation', () {
      final json = publicJson()
        ..['avatar'] = {
          'url': 'https://cdn.example.test/a.jpg',
          'alt_text': 'Me',
        }
        ..['cover'] = {'url': '/media/c.jpg', 'alt_text': null}
        ..['is_commercial'] = true
        ..['stats'] = {
          'events_created': 4,
          'events_attended': 9,
          'reputation': {
            'events_held': 4,
            'attendance_rate_percent': 80,
            'cancellations_90d': 1,
            'force_majeure_cancellations_90d': 2,
          },
        };

      final profile = _decode(json).toEntity();

      expect(profile.avatar?.url, 'https://cdn.example.test/a.jpg');
      expect(profile.avatar?.altText, 'Me');
      expect(profile.cover?.url, '/media/c.jpg');
      expect(profile.cover?.altText, isNull);
      expect(profile.isCommercial, isTrue);
      expect(profile.eventsCreated, 4);
      expect(profile.eventsAttended, 9);
      expect(profile.reputation?.attendanceRatePercent, 80);
      expect(profile.reputation?.cancellations90d, 1);
      expect(profile.reputation?.forceMajeureCancellations90d, 2);
    });

    test('keeps a null attendance rate below 3 recorded events', () {
      final json = publicJson()
        ..['stats'] = {
          'events_created': 1,
          'events_attended': 1,
          'reputation': {
            'events_held': 1,
            'attendance_rate_percent': null,
            'cancellations_90d': 0,
            'force_majeure_cancellations_90d': 0,
          },
        };

      final reputation = _decode(json).toEntity().reputation;

      expect(reputation, isNotNull);
      expect(reputation?.attendanceRatePercent, isNull);
    });
  });

  group('repository', () {
    late _MockRemote remote;
    late PublicProfileRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = PublicProfileRepositoryImpl(remote);
    });

    Failure? failureOf(Object error) {
      when(() => remote.getPublicProfile('u-2')).thenThrow(error);
      return null;
    }

    Future<Failure?> load() async => (await repository.getPublicProfile(
      'u-2',
    )).fold((failure) => failure, (_) => null);

    test('returns the mapped profile for the requested id', () async {
      when(
        () => remote.getPublicProfile('u-2'),
      ).thenAnswer((_) async => _decode(publicJson()));

      final result = await repository.getPublicProfile('u-2');

      expect(result.getOrElse(() => throw StateError('left')), publicProfile());
    });

    test(
      'PROFILE_NOT_AVAILABLE (404) is a ProfileNotAvailableFailure',
      () async {
        failureOf(_status(404, 'PROFILE_NOT_AVAILABLE'));

        final failure = await load();

        expect(failure, isA<ProfileNotAvailableFailure>());
        expect(failure?.details?.errorCode, 'PROFILE_NOT_AVAILABLE');
      },
    );

    test('USER_DELETED (410) is a UserDeletedFailure', () async {
      failureOf(_status(410, 'USER_DELETED'));

      expect(await load(), isA<UserDeletedFailure>());
    });

    test('another backend code stays a backend failure', () async {
      failureOf(_status(404, 'SOMETHING_ELSE'));

      final failure = await load();

      expect(failure, isA<BackendFailure>());
    });

    test('maps a lost connection to NoConnectionFailure', () async {
      failureOf(
        DioException(
          requestOptions: RequestOptions(path: '/v1/users/u-2'),
          type: DioExceptionType.connectionError,
          error: const SocketException('Network is unreachable'),
        ),
      );

      expect(await load(), isA<NoConnectionFailure>());
    });

    test('a 503 is not mapped to a profile failure', () async {
      failureOf(_status(503, 'DEPENDENCY_UNAVAILABLE'));

      final failure = await load();

      expect(failure, isNotNull);
      expect(failure, isNot(isA<ProfileNotAvailableFailure>()));
      expect(failure, isNot(isA<UserDeletedFailure>()));
    });

    test('turns a response that breaks the contract into a failure', () async {
      when(() => remote.getPublicProfile('u-2')).thenAnswer(
        (_) async => _decode(publicJson()..['stats'] = {'events_created': 'x'}),
      );

      expect(await load(), isA<UnknownFailure>());
    });
  });
}
