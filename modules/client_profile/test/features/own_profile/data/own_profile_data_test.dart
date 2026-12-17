import 'dart:io';

import 'package:client_profile/src/features/own_profile/data/api/own_profile_api.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/mappers/own_profile_mapper.dart';
import 'package:client_profile/src/features/own_profile/data/repositories/own_profile_repository_impl.dart';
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
    test('maps a new user: the name and no avatar', () {
      final profile = _decode(newUserJson()).toEntity();

      expect(profile.displayName, 'Aida Nur');
      expect(profile.avatar, isNull);
    });

    test('accepts unknown keys', () {
      final json = newUserJson()..['a_later_field'] = {'x': 1};

      expect(_decode(json).toEntity().displayName, 'Aida Nur');
    });

    test('maps the avatar', () {
      final json = newUserJson()
        ..['avatar'] = {
          'media_id': 'm-1',
          'url': 'https://cdn.example.test/a.jpg',
          'alt_text': 'Me',
          'width': 10,
          'height': 10,
        };

      final profile = _decode(json).toEntity();

      expect(profile.avatar?.url, 'https://cdn.example.test/a.jpg');
      expect(profile.avatar?.altText, 'Me');
      expect(profile.avatar?.mediaId, 'm-1');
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
        (_) async => _decode(newUserJson()..['display_name'] = 5),
      );

      final result = await repository.getOwnProfile();

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<InvalidResponseFailure>(),
      );
    });
  });
}
