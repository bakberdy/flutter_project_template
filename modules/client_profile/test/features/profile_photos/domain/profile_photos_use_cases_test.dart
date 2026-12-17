import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_access_denied_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_unsupported_format_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/change_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/describe_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/remove_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/restore_photo_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSelector extends Mock implements PhotoSelector {}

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
  late OwnProfileChanges changes;
  late int notified;
  late _MockAnalyticsProvider analytics;

  setUpAll(() {
    registerFallbackValue(PhotoKind.avatar);
    registerFallbackValue(_file());
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    selector = _MockSelector();
    repo = _MockRepo();
    changes = OwnProfileChanges();
    notified = 0;
    changes.stream.listen((_) => notified++);
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
  });

  tearDown(() => Analytics.initialize([]));

  group('ChangePhotoUseCase', () {
    late ChangePhotoUseCase useCase;
    final progress = <double>[];

    setUp(() {
      useCase = ChangePhotoUseCase(selector, repo, changes);
      progress.clear();
      when(
        () => repo.upload(
          kind: any(named: 'kind'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async => const Right(unit));
    });

    void picked(AppPickedFile? file) => when(
      () => selector.select(any(), editorTitle: any(named: 'editorTitle')),
    ).thenAnswer((_) async => Right(file));

    Future<Either<Failure, PhotoChangeOutcome>> run([
      PhotoKind kind = PhotoKind.avatar,
    ]) => useCase(
      ChangePhotoParams(
        kind: kind,
        editorTitle: 'Crop',
        onProgress: progress.add,
      ),
    );

    test('a picked photo is uploaded and tells the own profile', () async {
      picked(_file());

      final result = await run(PhotoKind.cover);

      expect(result.toOption().toNullable(), PhotoChangeOutcome.changed);
      expect(notified, 1);
      verify(
        () => repo.upload(
          kind: PhotoKind.cover,
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });

    test('cancelling the picker changes nothing', () async {
      picked(null);

      final result = await run();

      expect(result.toOption().toNullable(), PhotoChangeOutcome.cancelled);
      expect(notified, 0);
      verifyNever(
        () => repo.upload(
          kind: any(named: 'kind'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      );
    });

    test('a file over 10 MB is refused before any request (A14)', () async {
      picked(_file(size: ChangePhotoUseCase.maxBytes + 1));

      final failure = (await run()).swap().toOption().toNullable();

      expect(failure, isA<PhotoTooLargeFailure>());
      expect(notified, 0);
    });

    test('exactly 10 MB is accepted', () async {
      picked(_file(size: ChangePhotoUseCase.maxBytes));

      expect((await run()).isRight(), isTrue);
    });

    for (final type in ['image/gif', 'application/pdf', null]) {
      test('$type is refused as an unsupported format (A14)', () async {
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

    test('denied library access is passed on (A20)', () async {
      when(
        () => selector.select(any(), editorTitle: any(named: 'editorTitle')),
      ).thenAnswer(
        (_) async => const Left(PhotoAccessDeniedFailure(source: 't')),
      );

      final failure = (await run()).swap().toOption().toNullable();

      expect(failure, isA<PhotoAccessDeniedFailure>());
      verify(() => analytics.track(any())).called(1);
    });

    test('a failed upload tells nothing and is tracked once (A19)', () async {
      picked(_file());
      when(
        () => repo.upload(
          kind: any(named: 'kind'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

      final result = await run();

      expect(result.isLeft(), isTrue);
      expect(notified, 0);
      verify(() => analytics.track(any())).called(1);
    });
  });

  group('RemovePhotoUseCase and RestorePhotoUseCase', () {
    test('a removal tells the own profile', () async {
      when(() => repo.remove(any())).thenAnswer((_) async => const Right(unit));

      final result = await RemovePhotoUseCase(repo, changes)(PhotoKind.cover);

      expect(result.isRight(), isTrue);
      expect(notified, 1);
      verify(() => repo.remove(PhotoKind.cover)).called(1);
    });

    test('a failed removal tells nothing', () async {
      when(
        () => repo.remove(any()),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

      final result = await RemovePhotoUseCase(repo, changes)(PhotoKind.avatar);

      expect(result.isLeft(), isTrue);
      expect(notified, 0);
    });

    test('Undo puts the previous media object back', () async {
      when(
        () => repo.restore(any(), any()),
      ).thenAnswer((_) async => const Right(unit));

      final result = await RestorePhotoUseCase(repo, changes)(
        const RestorePhotoParams(kind: PhotoKind.avatar, mediaId: 'm-1'),
      );

      expect(result.isRight(), isTrue);
      expect(notified, 1);
      verify(() => repo.restore(PhotoKind.avatar, 'm-1')).called(1);
    });
  });

  group('DescribePhotoUseCase', () {
    late DescribePhotoUseCase useCase;

    setUp(() {
      useCase = DescribePhotoUseCase(repo, changes);
      when(
        () => repo.describe(
          mediaId: any(named: 'mediaId'),
          description: any(named: 'description'),
        ),
      ).thenAnswer((_) async => const Right(unit));
    });

    String? sent() =>
        verify(
              () => repo.describe(
                mediaId: 'm-1',
                description: captureAny(named: 'description'),
              ),
            ).captured.single
            as String?;

    test('the text is trimmed and saved', () async {
      await useCase(const DescribePhotoParams(mediaId: 'm-1', text: '  Me  '));

      expect(sent(), 'Me');
      expect(notified, 1);
    });

    test('an empty text clears the description', () async {
      await useCase(const DescribePhotoParams(mediaId: 'm-1', text: '   '));

      expect(sent(), isNull);
    });

    test('a text over 120 characters is cut to 120 (R12)', () async {
      await useCase(DescribePhotoParams(mediaId: 'm-1', text: 'a' * 130));

      expect(sent()?.length, 120);
    });
  });
}
