import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/data/repositories/profile_photos_repository_impl.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_unsupported_format_failure.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements ProfilePhotosRemoteDataSource {}

final _file = AppPickedFile(
  bytes: List<int>.filled(100, 1),
  filename: 'a.jpg',
  sourcePath: '/tmp/a.jpg',
  contentType: 'image/jpeg',
);

DioException _rejected(int status, String code) {
  final request = RequestOptions(path: '/avatar');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: <String, dynamic>{
        'message': 'x',
        'code': status,
        'details': <String, dynamic>{'statusCode': status, 'errorCode': code},
      },
    ),
  );
}

void main() {
  setUp(useSampleApiErrors);
  setUpAll(() => registerFallbackValue(_file));

  late _MockRemote remote;
  late ProfilePhotosRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = ProfilePhotosRepositoryImpl(remote);
  });

  test('upload hands the file and the progress callback on', () async {
    void onProgress(double progress) {}
    when(
      () => remote.uploadAvatar(
        file: any(named: 'file'),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenAnswer((_) async {});

    final result = await repository.upload(file: _file, onProgress: onProgress);

    expect(result.isRight(), isTrue);
    verify(
      () => remote.uploadAvatar(file: _file, onProgress: onProgress),
    ).called(1);
  });

  test('a rejected file maps to the reason of the data source', () async {
    when(
      () => remote.uploadAvatar(
        file: any(named: 'file'),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenThrow(_rejected(422, 'MEDIA_UNSUPPORTED_FORMAT'));
    final format = (await repository.upload(
      file: _file,
      onProgress: (_) {},
    )).swap().toOption().toNullable();
    expect(format, isA<PhotoUnsupportedFormatFailure>());

    when(
      () => remote.uploadAvatar(
        file: any(named: 'file'),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenThrow(_rejected(422, 'MEDIA_TOO_LARGE'));
    final large = (await repository.upload(
      file: _file,
      onProgress: (_) {},
    )).swap().toOption().toNullable();
    expect(large, isA<PhotoTooLargeFailure>());
  });

  test('another failure of the upload stays generic', () async {
    when(
      () => remote.uploadAvatar(
        file: any(named: 'file'),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenThrow(_rejected(403, 'SOMETHING'));

    final failure = (await repository.upload(
      file: _file,
      onProgress: (_) {},
    )).swap().toOption().toNullable();

    expect(failure, isNot(isA<PhotoTooLargeFailure>()));
    expect(failure, isNotNull);
  });

  test('remove asks the data source to remove the avatar', () async {
    when(() => remote.removeAvatar()).thenAnswer((_) async {});

    expect((await repository.remove()).isRight(), isTrue);
    verify(() => remote.removeAvatar()).called(1);
  });
}
