import 'package:client_profile/src/features/profile_editor/data/api/profile_editor_api.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/repositories/profile_editor_repository_impl.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/catalog_item_invalid_failure.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/display_name_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/profile_editor_fixtures.dart';

class _MockRemote extends Mock implements ProfileEditorRemoteDataSource {}

Map<String, Object?> _response({String name = 'Aida Nur'}) => {
  'user_id': 'u-1',
  'display_name': name,
  'avatar': null,
  'cover': null,
  'interests': [
    {'id': 'cat-hiking', 'name': 'Hiking'},
  ],
  'spoken_languages': ['ru'],
  'city': {'id': 'city-almaty', 'name': 'Almaty'},
  'months_on_platform': 3,
  'commercial': {'is_commercial': false},
  'gender': null,
  'stats': {'events_created': 0, 'events_attended': 0, 'reputation': null},
  'reliability': {
    'percent': 100,
    'confirmations_counted': 0,
    'restriction': null,
  },
};

DioException _backend(int status, String code) {
  final request = RequestOptions(path: '/v1/users/me/profile');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: <String, dynamic>{
        'message': 'x',
        'code': status,
        'details': <String, dynamic>{'status_code': status, 'error_code': code},
      },
    ),
  );
}

void main() {
  late _MockRemote remote;
  late ProfileEditorRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(const UserProfileUpdateRequest()));

  setUp(() {
    remote = _MockRemote();
    repository = ProfileEditorRepositoryImpl(remote);
  });

  test('load reads the ids the editor needs', () async {
    when(
      () => remote.getOwnProfile(),
    ).thenAnswer((_) async => UserOwnProfileResponse.fromJson(_response()));

    final profile = (await repository.load()).toOption().toNullable();

    expect(profile, savedProfile);
  });

  test('save sends the trimmed name, ids and languages', () async {
    when(() => remote.update(any())).thenAnswer(
      (_) async => UserOwnProfileResponse.fromJson(_response(name: 'Aida')),
    );

    final saved = (await repository.save(
      savedProfile.copyWith(displayName: '  Aida ', languages: ['ru', 'kk']),
    )).toOption().toNullable();

    final request =
        verify(() => remote.update(captureAny())).captured.single
            as UserProfileUpdateRequest;
    expect(request.toJson(), {
      'display_name': 'Aida',
      'interest_ids': ['cat-hiking'],
      'spoken_languages': ['ru', 'kk'],
      'city_id': 'city-almaty',
    });
    expect(saved?.displayName, 'Aida');
  });

  for (final (code, matcher) in <(String, Matcher)>[
    ('INVALID_DISPLAY_NAME', isA<DisplayNameInvalidFailure>()),
    ('DISPLAY_NAME_NOT_ALLOWED', isA<DisplayNameNotAllowedFailure>()),
    ('CATALOG_ITEM_INVALID', isA<CatalogItemInvalidFailure>()),
  ]) {
    test('$code maps to its typed failure', () async {
      when(() => remote.update(any())).thenThrow(_backend(422, code));

      final failure = (await repository.save(
        savedProfile,
      )).swap().toOption().toNullable();

      expect(failure, matcher);
    });
  }

  test('an unknown code and a malformed answer stay generic', () async {
    when(() => remote.update(any())).thenThrow(_backend(422, 'SOMETHING'));
    expect(
      (await repository.save(savedProfile)).swap().toOption().toNullable(),
      isNot(isA<DisplayNameInvalidFailure>()),
    );

    when(() => remote.getOwnProfile()).thenAnswer(
      (_) async => UserOwnProfileResponse.fromJson(<String, Object?>{}),
    );
    expect((await repository.load()).isLeft(), isTrue);
  });
}
