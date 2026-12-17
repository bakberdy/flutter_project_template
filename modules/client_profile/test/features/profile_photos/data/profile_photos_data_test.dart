import 'package:client_profile/src/features/profile_photos/data/api/profile_photos_api.dart';
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/data/repositories/profile_photos_repository_impl.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_unsupported_format_failure.dart';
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

DioException _backend(int status, String code) {
  final request = RequestOptions(path: '/v1/media');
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

MediaUploadResponse _reserved() => MediaUploadResponse.fromJson({
  'media_id': 'm-1',
  'upload_url': 'https://storage.example/put',
  'upload_method': 'PUT',
  'upload_headers': {'Content-Type': 'image/jpeg'},
  'upload_expires_at': '2026-12-01T10:15:00Z',
});

void main() {
  late _MockRemote remote;
  late ProfilePhotosRepositoryImpl repository;
  late List<String> calls;

  setUpAll(() => registerFallbackValue(PhotoKind.avatar));

  setUp(() {
    remote = _MockRemote();
    repository = ProfilePhotosRepositoryImpl(remote);
    calls = [];
    when(
      () => remote.createUpload(
        kind: any(named: 'kind'),
        contentType: any(named: 'contentType'),
        sizeBytes: any(named: 'sizeBytes'),
      ),
    ).thenAnswer((_) async {
      calls.add('create');
      return _reserved();
    });
    when(
      () => remote.putBytes(
        url: any(named: 'url'),
        headers: any(named: 'headers'),
        bytes: any(named: 'bytes'),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenAnswer((_) async => calls.add('put'));
    when(() => remote.completeUpload(any())).thenAnswer((_) async {
      calls.add('complete');
      return MediaObjectResponse.fromJson({
        'media_id': 'm-1',
        'purpose': 'avatar',
        'status': 'ready',
        'rejection_reason': null,
        'visibility': 'visible',
        'image': null,
        'created_at': '2026-12-01T10:00:00Z',
      });
    });
    when(() => remote.attach(any(), any())).thenAnswer((_) async {
      calls.add('attach');
    });
  });

  test('upload reserves, sends, completes, then attaches, in order', () async {
    final result = await repository.upload(
      kind: PhotoKind.avatar,
      file: _file,
      onProgress: (_) {},
    );

    expect(result.isRight(), isTrue);
    expect(calls, ['create', 'put', 'complete', 'attach']);
    verify(() => remote.attach(PhotoKind.avatar, 'm-1')).called(1);
  });

  test('a failed send attaches nothing: the previous photo stays', () async {
    when(
      () => remote.putBytes(
        url: any(named: 'url'),
        headers: any(named: 'headers'),
        bytes: any(named: 'bytes'),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenAnswer((_) async => throw _backend(403, 'X'));

    final result = await repository.upload(
      kind: PhotoKind.cover,
      file: _file,
      onProgress: (_) {},
    );

    expect(result.isLeft(), isTrue);
    verifyNever(() => remote.attach(any(), any()));
  });

  test('a rejected file maps to the reason of the server (A14)', () async {
    when(() => remote.completeUpload(any())).thenThrow(
      _backend(422, 'MEDIA_UNSUPPORTED_FORMAT'),
    );
    final format = (await repository.upload(
      kind: PhotoKind.avatar,
      file: _file,
      onProgress: (_) {},
    )).swap().toOption().toNullable();
    expect(format, isA<PhotoUnsupportedFormatFailure>());

    when(
      () => remote.createUpload(
        kind: any(named: 'kind'),
        contentType: any(named: 'contentType'),
        sizeBytes: any(named: 'sizeBytes'),
      ),
    ).thenThrow(_backend(422, 'MEDIA_TOO_LARGE'));
    final large = (await repository.upload(
      kind: PhotoKind.avatar,
      file: _file,
      onProgress: (_) {},
    )).swap().toOption().toNullable();
    expect(large, isA<PhotoTooLargeFailure>());
  });

  test('a file without a content type is not sent', () async {
    final result = await repository.upload(
      kind: PhotoKind.avatar,
      file: const AppPickedFile(
        bytes: [1],
        filename: 'a',
        sourcePath: '/a',
      ),
      onProgress: (_) {},
    );

    expect(result.isLeft(), isTrue);
    expect(calls, isEmpty);
  });

  test('remove, restore and describe go to their operations', () async {
    when(() => remote.detach(any())).thenAnswer((_) async {});
    when(() => remote.setAltText(any(), any())).thenAnswer((_) async {});

    expect((await repository.remove(PhotoKind.cover)).isRight(), isTrue);
    expect(
      (await repository.restore(PhotoKind.cover, 'm-2')).isRight(),
      isTrue,
    );
    expect(
      (await repository.describe(
        mediaId: 'm-2',
        description: 'A mountain',
      )).isRight(),
      isTrue,
    );

    verify(() => remote.detach(PhotoKind.cover)).called(1);
    verify(() => remote.attach(PhotoKind.cover, 'm-2')).called(1);
    verify(() => remote.setAltText('m-2', 'A mountain')).called(1);
  });
}
