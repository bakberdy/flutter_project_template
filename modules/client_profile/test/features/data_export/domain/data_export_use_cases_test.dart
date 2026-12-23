import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/forget_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/request_data_export_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support/export_fixtures.dart';

class _MockRepo extends Mock implements DataExportRepository {}

class _MockUsers extends Mock implements UserRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

User _user(String id) => User(
  id: id,
  email: '$id@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: null,
);

void main() {
  late _MockRepo repo;
  late _MockAnalyticsProvider analytics;

  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    repo = _MockRepo();
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    sl.registerSingleton(Analytics([analytics]));
  });

  tearDown(() => sl.unregister<Analytics>());

  test('the DataExport lets a new request in only after expiry and 24 h', () {
    final expired = exportOf(DataExportStatus.expired);
    expect(expired.canRequestAgain(DateTime.utc(2026, 11, 30, 9)), isFalse);
    expect(expired.canRequestAgain(DateTime.utc(2026, 11, 30, 10)), isTrue);
    final ready = exportOf(DataExportStatus.ready);
    expect(ready.canRequestAgain(DateTime.utc(2026, 12, 30)), isFalse);
  });

  test('LoadDataExportUseCase returns the export, or null when none', () async {
    when(() => repo.current()).thenAnswer((_) async => const Right(null));
    expect(
      (await LoadDataExportUseCase(repo)(const NoParams()))
          .toOption()
          .toNullable(),
      isNull,
    );

    final preparing = exportOf(DataExportStatus.preparing);
    when(() => repo.current()).thenAnswer((_) async => Right(preparing));
    expect(
      (await LoadDataExportUseCase(repo)(const NoParams()))
          .toOption()
          .toNullable(),
      preparing,
    );
  });

  test('a failed load is tracked once', () async {
    when(
      () => repo.current(),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

    expect(
      (await LoadDataExportUseCase(repo)(const NoParams())).isLeft(),
      isTrue,
    );
    verify(() => analytics.track(any())).called(1);
  });

  group('RequestDataExportUseCase', () {
    final preparing = exportOf(DataExportStatus.preparing);
    late User? saved;
    late _MockUsers users;
    late RequestDataExportUseCase request;

    setUp(() {
      saved = _user('u-1');
      users = _MockUsers();
      when(() => users.savedUser()).thenAnswer((_) async => Right(saved));
      when(() => repo.request()).thenAnswer((_) async => Right(preparing));
      when(
        () => repo.remember(any()),
      ).thenAnswer((_) async => const Right(unit));
      request = RequestDataExportUseCase(repo, users);
    });

    test('returns the export of the server and remembers it', () async {
      final result = await request(const NoParams());

      expect(result.toOption().toNullable(), preparing);
      verify(() => repo.remember(preparing.id)).called(1);
    });

    for (final (change, after) in [
      ('signed out', null),
      ('was replaced by another', _user('u-2')),
    ]) {
      test('an export that arrives after its user $change is not '
          'remembered', () async {
        when(() => repo.request()).thenAnswer((_) async {
          saved = after;
          return Right(preparing);
        });

        final result = await request(const NoParams());

        expect(result.toOption().toNullable(), preparing);
        verifyNever(() => repo.remember(any()));
      });
    }

    test('an export of an unknown user is not remembered', () async {
      saved = null;

      expect((await request(const NoParams())).isRight(), isTrue);
      verifyNever(() => repo.remember(any()));
    });

    test('an export is not remembered while the saved user cannot be '
        'read', () async {
      when(
        () => users.savedUser(),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 't')));

      expect((await request(const NoParams())).isRight(), isTrue);
      verifyNever(() => repo.remember(any()));
    });

    test('a failed request remembers nothing and is tracked once', () async {
      when(
        () => repo.request(),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

      expect((await request(const NoParams())).isLeft(), isTrue);
      verifyNever(() => repo.remember(any()));
      verify(() => analytics.track(any())).called(1);
    });

    test('an export that cannot be remembered is a failure, tracked '
        'once', () async {
      when(
        () => repo.remember(any()),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 't')));

      expect((await request(const NoParams())).isLeft(), isTrue);
      verify(() => analytics.track(any())).called(1);
    });
  });

  test('ForgetDataExportUseCase forgets the remembered export', () async {
    when(() => repo.forget()).thenAnswer((_) async => const Right(unit));

    final result = await ForgetDataExportUseCase(repo)(const NoParams());

    expect(result.isRight(), isTrue);
    verify(() => repo.forget()).called(1);
  });
}
