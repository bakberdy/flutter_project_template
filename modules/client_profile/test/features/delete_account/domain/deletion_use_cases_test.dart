import 'package:client_profile/src/common/domain/repositories/profile_photo_cache_repository.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/domain/repositories/account_deletion_repository.dart';
import 'package:client_profile/src/features/delete_account/domain/repositories/local_account_data_repository.dart';
import 'package:client_profile/src/features/delete_account/domain/usecases/load_deletion_preview_use_case.dart';
import 'package:client_profile/src/features/delete_account/domain/usecases/submit_account_deletion_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/deletion_fixtures.dart';

class _MockRepo extends Mock implements AccountDeletionRepository {}

class _MockLocalData extends Mock implements LocalAccountDataRepository {}

class _MockPhotos extends Mock implements ProfilePhotoCacheRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepo repo;
  late _MockLocalData localData;
  late _MockPhotos photos;
  late SubmitAccountDeletionUseCase submit;
  late _MockAnalyticsProvider analytics;

  setUpAll(() {
    registerFallbackValue(DeletionReason.userRequest);
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    repo = _MockRepo();
    localData = _MockLocalData();
    photos = _MockPhotos();
    when(localData.clear).thenAnswer((_) async => const Right(unit));
    when(photos.clear).thenAnswer((_) async => const Right(unit));
    submit = SubmitAccountDeletionUseCase(repo, localData, photos);
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    sl.registerSingleton(Analytics([analytics]));
  });

  tearDown(() => sl.unregister<Analytics>());

  test('LoadDeletionPreviewUseCase returns the consequences', () async {
    when(() => repo.preview()).thenAnswer((_) async => const Right(preview));

    final result = await LoadDeletionPreviewUseCase(repo)(const NoParams());

    expect(result.toOption().toNullable(), preview);
  });

  test('a failed preview is tracked once', () async {
    when(
      () => repo.preview(),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

    final result = await LoadDeletionPreviewUseCase(repo)(const NoParams());

    expect(result.isLeft(), isTrue);
    verify(() => analytics.track(any())).called(1);
  });

  for (final reason in DeletionReason.values) {
    test('the request carries the reason $reason', () async {
      when(
        () => repo.request(any()),
      ).thenAnswer((_) async => Right(requested));

      final result = await submit(reason);

      expect(result.toOption().toNullable(), requested);
      verify(() => repo.request(reason)).called(1);
    });
  }

  test('a failed request is tracked once and returned', () async {
    when(
      () => repo.request(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

    final result = await submit(DeletionReason.userRequest);

    expect(result.isLeft(), isTrue);
    verify(() => analytics.track(any())).called(1);
    verifyNever(localData.clear);
    verifyNever(photos.clear);
  });

  test('a deletion that went through clears the data on the device', () async {
    when(
      () => repo.request(any()),
    ).thenAnswer((_) async => Right(requested));

    await submit(DeletionReason.userRequest);

    verify(localData.clear).called(1);
    verify(photos.clear).called(1);
  });

  test(
    'a device that cannot clear itself does not fail the deletion',
    () async {
      when(
        () => repo.request(any()),
      ).thenAnswer((_) async => Right(requested));
      when(localData.clear).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 't')),
      );

      final result = await submit(DeletionReason.userRequest);

      expect(result.isRight(), isTrue);
      verify(photos.clear).called(1);
    },
  );

  test('photos that cannot be cleared do not fail the deletion', () async {
    when(
      () => repo.request(any()),
    ).thenAnswer((_) async => Right(requested));
    when(photos.clear).thenAnswer(
      (_) async => const Left(UnknownFailure(source: 't')),
    );

    final result = await submit(DeletionReason.userRequest);

    expect(result.toOption().toNullable(), requested);
  });
}
