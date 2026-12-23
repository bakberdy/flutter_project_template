import 'package:client_profile/src/features/profile_photos/domain/entities/photo_outcome.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_access_denied_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_unsupported_format_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/photo_selection_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/change_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/remove_photo_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSelector extends Mock implements PhotoSelectionRepository {}

class _MockRepo extends Mock implements ProfilePhotosRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

AppPickedFile _file({int size = 1000, String? type = 'image/jpeg'}) =>
    AppPickedFile(
      bytes: List<int>.filled(size, 1),
      filename: 'a.jpg',
      sourcePath: '/tmp/a.jpg',
      contentType: type,
    );

void main() {
  late _MockSelector selector;
  late _MockRepo repo;
  late _MockAnalyticsProvider analytics;

  setUpAll(() {
    registerFallbackValue(_file());
    registerFallbackValue(PhotoSource.library);
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    selector = _MockSelector();
    repo = _MockRepo();
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    sl.registerSingleton(Analytics([analytics]));
  });

  tearDown(() => sl.unregister<Analytics>());

  group('ChangePhotoUseCase', () {
    late ChangePhotoUseCase useCase;
    final progress = <double>[];
    var source = PhotoSource.library;

    setUp(() {
      useCase = ChangePhotoUseCase(selector, repo);
      progress.clear();
      source = PhotoSource.library;
      when(
        () => repo.upload(
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async => const Right(unit));
    });

    void picked(AppPickedFile? file) => when(
      () => selector.select(
        source: any(named: 'source'),
        editorTitle: any(named: 'editorTitle'),
      ),
    ).thenAnswer((_) async => Right(file));

    Future<Either<Failure, PhotoOutcome>> run() => useCase(
      ChangePhotoParams(
        source: source,
        editorTitle: 'Crop',
        onProgress: progress.add,
      ),
    );

    test('a picked photo is uploaded', () async {
      picked(_file());

      final result = await run();

      expect(result.toOption().toNullable(), const PhotoOutcome.updated());
      verify(
        () => repo.upload(
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });

    test('the source the user chose reaches the picker', () async {
      picked(_file());
      source = PhotoSource.camera;

      await run();

      verify(
        () => selector.select(
          source: PhotoSource.camera,
          editorTitle: 'Crop',
        ),
      ).called(1);
    });

    test('cancelling the picker changes nothing', () async {
      picked(null);

      final result = await run();

      expect(result.toOption().toNullable(), const PhotoOutcome.unchanged());
      verifyNever(
        () => repo.upload(
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      );
    });

    test('a file over 10 MB is refused before any request', () async {
      picked(_file(size: ChangePhotoUseCase.maxBytes + 1));

      final failure = (await run()).swap().toOption().toNullable();

      expect(failure, isA<PhotoTooLargeFailure>());
    });

    test('exactly 10 MB is accepted', () async {
      picked(_file(size: ChangePhotoUseCase.maxBytes));

      expect((await run()).isRight(), isTrue);
    });

    for (final type in ['image/gif', 'application/pdf', null]) {
      test('$type is refused as an unsupported format', () async {
        picked(_file(type: type));

        final failure = (await run()).swap().toOption().toNullable();

        expect(failure, isA<PhotoUnsupportedFormatFailure>());
      });
    }

    for (final type in ['image/png', 'image/heic']) {
      test('$type is accepted', () async {
        picked(_file(type: type));

        expect((await run()).isRight(), isTrue);
      });
    }

    test('denied library access is its own outcome', () async {
      when(
        () => selector.select(
          source: any(named: 'source'),
          editorTitle: any(named: 'editorTitle'),
        ),
      ).thenAnswer(
        (_) async => const Left(PhotoAccessDeniedFailure(source: 't')),
      );

      final result = await run();

      expect(
        result.toOption().toNullable(),
        const PhotoOutcome.accessDenied(),
      );
      verify(() => analytics.track(any())).called(1);
    });

    test('a failed upload is tracked once', () async {
      picked(_file());
      when(
        () => repo.upload(
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

      final result = await run();

      expect(result.isLeft(), isTrue);
      verify(() => analytics.track(any())).called(1);
    });
  });

  group('RemovePhotoUseCase', () {
    test('removes the photo', () async {
      when(repo.remove).thenAnswer((_) async => const Right(unit));

      final result = await RemovePhotoUseCase(repo)(const NoParams());

      expect(result.isRight(), isTrue);
      verify(repo.remove).called(1);
    });

    test('a failed removal is returned', () async {
      when(
        repo.remove,
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

      final result = await RemovePhotoUseCase(repo)(const NoParams());

      expect(result.isLeft(), isTrue);
    });
  });
}
