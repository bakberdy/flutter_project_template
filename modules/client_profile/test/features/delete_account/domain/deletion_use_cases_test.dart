import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/domain/repositories/account_deletion_repository.dart';
import 'package:client_profile/src/features/delete_account/domain/usecases/load_deletion_preview_use_case.dart';
import 'package:client_profile/src/features/delete_account/domain/usecases/submit_account_deletion_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/deletion_fixtures.dart';

class _MockRepo extends Mock implements AccountDeletionRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepo repo;
  late _MockAnalyticsProvider analytics;

  setUpAll(() {
    registerFallbackValue(DeletionReason.userRequest);
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    repo = _MockRepo();
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
  });

  tearDown(() => Analytics.initialize([]));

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

      final result = await SubmitAccountDeletionUseCase(repo)(reason);

      expect(result.toOption().toNullable(), requested);
      verify(() => repo.request(reason)).called(1);
    });
  }

  test('a failed request is tracked once and returned', () async {
    when(
      () => repo.request(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

    final result = await SubmitAccountDeletionUseCase(repo)(
      DeletionReason.userRequest,
    );

    expect(result.isLeft(), isTrue);
    verify(() => analytics.track(any())).called(1);
  });
}
