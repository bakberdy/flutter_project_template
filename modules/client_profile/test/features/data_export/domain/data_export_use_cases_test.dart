import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/request_data_export_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/export_fixtures.dart';

class _MockRepo extends Mock implements DataExportRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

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

  test('RequestDataExportUseCase returns the export of the server', () async {
    final preparing = exportOf(DataExportStatus.preparing);
    when(() => repo.request()).thenAnswer((_) async => Right(preparing));

    final result = await RequestDataExportUseCase(repo)(const NoParams());

    expect(result.toOption().toNullable(), preparing);
  });
}
