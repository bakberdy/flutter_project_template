import 'dart:io';

import 'package:client_profile/src/features/own_profile/data/api/own_profile_api.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/mappers/own_profile_mapper.dart';
import 'package:client_profile/src/features/own_profile/data/repositories/own_profile_repository_impl.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_appeal_status.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/own_profile_fixtures.dart';

class _MockRemote extends Mock implements OwnProfileRemoteDataSource {}

UserOwnProfileResponse _decode(Map<String, Object?> json) =>
    UserOwnProfileResponse.fromJson(json);

void main() {
  group('mapper', () {
    test('maps a new user: zeros, no reputation, no reliability value', () {
      final profile = _decode(newUserJson()).toEntity();

      expect(profile.displayName, 'Aida Nur');
      expect(profile.city, 'Almaty');
      expect(profile.interests, ['Hiking', 'Chess']);
      expect(profile.languages, ['ru', 'kk']);
      expect(profile.monthsOnPlatform, 0);
      expect(profile.isCommercial, isFalse);
      expect(profile.eventsCreated, 0);
      expect(profile.eventsAttended, 0);
      expect(profile.avatar, isNull);
      expect(profile.cover, isNull);
      expect(profile.reputation, isNull);
      expect(profile.reliability.percent, isNull);
      expect(profile.reliability.restriction, isNull);
    });

    test('accepts unknown keys and never reads the owner-only gender', () {
      final json = newUserJson()
        ..['a_later_field'] = {'x': 1}
        ..['stats'] = {
          'events_created': 2,
          'events_attended': 5,
          'reputation': null,
          'another': 'value',
        };

      final profile = _decode(json).toEntity();

      expect(profile.eventsCreated, 2);
      expect(profile.eventsAttended, 5);
    });

    test('maps images, the Commercial flag and the reputation', () {
      final json = newUserJson()
        ..['avatar'] = {
          'media_id': 'm-1',
          'url': 'https://cdn.example.test/a.jpg',
          'alt_text': 'Me',
          'width': 10,
          'height': 10,
        }
        ..['cover'] = {
          'media_id': 'm-2',
          'url': '/media/c.jpg',
          'alt_text': null,
          'width': 30,
          'height': 10,
        }
        ..['commercial'] = {'is_commercial': true, 'set_by': 'moderator'}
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
      expect(profile.reputation?.attendanceRatePercent, 80);
      expect(profile.reputation?.cancellations90d, 1);
      expect(profile.reputation?.forceMajeureCancellations90d, 2);
    });

    test('keeps a null attendance rate below 3 recorded events', () {
      final json = newUserJson()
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

    test('maps a restriction and every appeal status', () {
      OwnAppealStatus? statusOf(String? appeal) {
        final json = newUserJson()
          ..['reliability'] = {
            'percent': 40,
            'confirmations_counted': 6,
            'restriction': {
              'since': '2026-11-03T12:00:00Z',
              'reason': 'Attendance 40 % is below 60 %.',
              'decision_id': 'decision-1',
              'appeal_status': appeal,
            },
          };
        final restriction = _decode(json).toEntity().reliability.restriction;
        expect(restriction?.decisionId, 'decision-1');
        expect(restriction?.since, DateTime.utc(2026, 11, 3, 12));
        return restriction?.appealStatus;
      }

      expect(statusOf(null), isNull);
      expect(statusOf('under_review'), OwnAppealStatus.underReview);
      expect(statusOf('upheld'), OwnAppealStatus.upheld);
      expect(statusOf('rejected'), OwnAppealStatus.rejected);
      // An unknown status still means an appeal exists.
      expect(statusOf('something_new'), OwnAppealStatus.underReview);
    });
  });

  group('repository', () {
    late _MockRemote remote;
    late OwnProfileRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = OwnProfileRepositoryImpl(remote);
    });

    test('returns the mapped profile', () async {
      when(remote.getOwnProfile)
          .thenAnswer((_) async => _decode(newUserJson()));

      final result = await repository.getOwnProfile();

      expect(result.getOrElse(() => throw StateError('left')), profile());
    });

    test('maps a lost connection to NoConnectionFailure', () async {
      when(remote.getOwnProfile).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/v1/users/me/profile'),
          type: DioExceptionType.connectionError,
          error: const SocketException('Network is unreachable'),
        ),
      );

      final result = await repository.getOwnProfile();

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<NoConnectionFailure>(),
      );
    });

    test('turns a response that breaks the contract into a failure', () async {
      when(remote.getOwnProfile).thenAnswer(
        (_) async =>
            _decode(newUserJson()..['stats'] = {'events_created': 'x'}),
      );

      final result = await repository.getOwnProfile();

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<UnknownFailure>(),
      );
    });
  });
}
