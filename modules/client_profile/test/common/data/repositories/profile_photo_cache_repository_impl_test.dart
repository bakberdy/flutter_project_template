import 'dart:async';
import 'dart:io';

import 'package:client_profile/src/common/data/datasources/profile_photo_local_data_source.dart';
import 'package:client_profile/src/common/data/repositories/profile_photo_cache_repository_impl.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPhotos extends Mock implements ProfilePhotoLocalDataSource {}

void main() {
  late _MockPhotos photos;
  late ProfilePhotoCacheRepositoryImpl cache;

  setUp(() {
    photos = _MockPhotos();
    when(photos.deleteFiles).thenAnswer((_) async {});
    cache = ProfilePhotoCacheRepositoryImpl(photos);
  });

  test('clear drops the pictures and deletes the files', () async {
    expect(await cache.clear(), const Right<Failure, Unit>(unit));

    verifyInOrder([photos.clearMemory, photos.deleteFiles]);
  });

  test('the memory is empty before the files are gone', () async {
    final deleted = Completer<void>();
    when(photos.deleteFiles).thenAnswer((_) => deleted.future);

    final cleared = cache.clear();

    // At once: a frame that is built now shows no old photo.
    verify(photos.clearMemory).called(1);
    deleted.complete();
    expect((await cleared).isRight(), isTrue);
  });

  test('files that cannot be deleted answer a failure', () async {
    when(photos.deleteFiles).thenAnswer(
      (_) async => throw const FileSystemException('denied'),
    );

    final result = await cache.clear();

    expect(
      result.swap().toOption().toNullable(),
      isA<UnknownFailure>().having(
        (failure) => failure.source,
        'source',
        'ProfilePhotoCacheRepositoryImpl.clear',
      ),
    );
    verify(photos.clearMemory).called(1);
  });

  test('a memory that cannot be cleared does not keep the files', () async {
    when(photos.clearMemory).thenThrow(StateError('x'));

    expect((await cache.clear()).isLeft(), isTrue);

    verify(photos.deleteFiles).called(1);
  });

  test('building it deletes the files of older versions', () async {
    await ProfilePhotoCacheRepositoryImpl.create(photos);

    verify(photos.deleteFiles).called(1);
    verifyNever(photos.clearMemory);
  });

  test('files that cannot be deleted do not stop the start', () async {
    when(photos.deleteFiles).thenAnswer(
      (_) async => throw const FileSystemException('denied'),
    );

    await expectLater(
      ProfilePhotoCacheRepositoryImpl.create(photos),
      completes,
    );
  });
}
