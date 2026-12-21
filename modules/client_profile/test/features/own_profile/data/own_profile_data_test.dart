import 'dart:io';

import 'package:client_profile/src/common/domain/linked_provider.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/models/own_profile_model/own_profile_model.dart';
import 'package:client_profile/src/features/own_profile/data/repositories/own_profile_repository_impl.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/own_profile_fixtures.dart';

class _MockRemote extends Mock implements OwnProfileRemoteDataSource {}

const _record = OwnProfileModel(
  displayName: 'Aida Nur',
  phoneNumber: '+1 202 555 0143',
);

void main() {
  group('model', () {
    test('reads a new account: the name and no avatar', () {
      final profile = OwnProfileModel.fromJson(const {
        'display_name': 'Aida Nur',
        'phone_number': '+1 202 555 0143',
      });

      expect(profile.props, _record.props);
      expect(profile.avatarUrl, isNull);
      expect(profile.linkedProvider, isNull);
    });

    test('writes the avatar and the linked sign-in method it reads', () {
      const json = {
        'display_name': 'Aida Nur',
        'avatar_url': 'https://cdn.example.test/a.jpg',
        'phone_number': null,
        'linked_provider': 'apple',
      };

      final profile = OwnProfileModel.fromJson(json);

      expect(profile.linkedProvider, LinkedProvider.apple);
      expect(profile.toJson(), json);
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
      when(remote.getOwnProfile).thenAnswer((_) async => _record);

      final result = await repository.getOwnProfile();

      expect(
        result.getOrElse(() => throw StateError('left')).props,
        profile().props,
      );
    });

    test('maps a lost connection to NoConnectionFailure', () async {
      when(remote.getOwnProfile).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/profile'),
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

    test('turns an answer that cannot be read into a failure', () async {
      when(remote.getOwnProfile).thenThrow(StateError('unreadable'));

      final result = await repository.getOwnProfile();

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<InvalidResponseFailure>(),
      );
    });
  });
}
