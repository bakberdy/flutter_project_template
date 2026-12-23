import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/models/editable_profile_model/editable_profile_model.dart';
import 'package:client_profile/src/features/profile_editor/data/repositories/profile_editor_repository_impl.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/display_name_failure.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/profile_editor_fixtures.dart';

class _MockRemote extends Mock implements ProfileEditorRemoteDataSource {}

EditableProfileModel _record({String name = 'Aida Nur'}) =>
    EditableProfileModel(displayName: name);

DioException _backend(int status, String code, {String? field}) {
  final request = RequestOptions(path: '/profile');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: <String, dynamic>{
        'message': 'x',
        'code': status,
        'details': <String, dynamic>{
          'statusCode': status,
          'errorCode': code,
          if (field != null)
            'fieldErrors': [
              {'field': field, 'message': 'Taken'},
            ],
        },
      },
    ),
  );
}

void main() {
  setUp(useSampleApiErrors);
  late _MockRemote remote;
  late ProfileEditorRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = ProfileEditorRepositoryImpl(remote);
  });

  test('load reads the name the editor needs', () async {
    when(
      () => remote.getOwnProfile(),
    ).thenAnswer((_) async => _record());

    final profile = (await repository.load()).toOption().toNullable();

    expect(profile?.props, savedProfile.props);
  });

  test('save sends the trimmed name', () async {
    when(
      () => remote.updateDisplayName(any()),
    ).thenAnswer((_) async => _record(name: 'Aida'));

    final saved = (await repository.save(
      savedProfile.copyWith(displayName: '  Aida '),
    )).toOption().toNullable();

    verify(() => remote.updateDisplayName('Aida')).called(1);
    expect(saved?.displayName, 'Aida');
  });

  for (final (code, matcher) in <(String, Matcher)>[
    ('INVALID_DISPLAY_NAME', isA<DisplayNameInvalidFailure>()),
    ('DISPLAY_NAME_NOT_ALLOWED', isA<DisplayNameNotAllowedFailure>()),
  ]) {
    test('$code maps to its typed failure', () async {
      when(() => remote.updateDisplayName(any()))
          .thenThrow(_backend(422, code));

      final failure = (await repository.save(
        savedProfile,
      )).swap().toOption().toNullable();

      expect(failure, matcher);
    });
  }

  test('a field error of the name is a rejected name, of another field it '
      'stays generic', () async {
    Future<Failure?> save(String field) async {
      when(
        () => remote.updateDisplayName(any()),
      ).thenThrow(_backend(422, 'VALIDATION_FAILED', field: field));
      return (await repository.save(
        savedProfile,
      )).swap().toOption().toNullable();
    }

    expect(await save('display_name'), isA<DisplayNameRejectedFailure>());
    expect(await save('avatar'), isA<BackendFailure>());
  });

  test('an unknown code and an unreadable answer stay generic', () async {
    when(() => remote.updateDisplayName(any()))
        .thenThrow(_backend(422, 'SOMETHING'));
    expect(
      (await repository.save(savedProfile)).swap().toOption().toNullable(),
      isNot(isA<DisplayNameInvalidFailure>()),
    );

    when(() => remote.getOwnProfile()).thenThrow(StateError('unreadable'));
    expect((await repository.load()).isLeft(), isTrue);
  });
}
