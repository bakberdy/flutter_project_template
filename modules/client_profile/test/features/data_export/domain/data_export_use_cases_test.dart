import 'package:client_profile/src/common/domain/link_not_opened_failure.dart';
import 'package:client_profile/src/common/domain/repositories/external_link_repository.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/open_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/request_data_export_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/export_fixtures.dart';

class _MockRepo extends Mock implements DataExportRepository {}

class _MockLauncher extends Mock implements ExternalLinkRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepo repo;
  late _MockLauncher launcher;
  late _MockAnalyticsProvider analytics;

  setUpAll(() {
    registerFallbackValue(Uri());
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    repo = _MockRepo();
    launcher = _MockLauncher();
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
  });

  tearDown(() => Analytics.initialize([]));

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

  group('OpenDataExportUseCase', () {
    final link = Uri.parse('https://files.example/export.json?sig=1');

    test('opens the fresh signed link', () async {
      when(() => repo.downloadLink(any())).thenAnswer((_) async => Right(link));
      when(
        () => launcher.open(any()),
      ).thenAnswer((_) async => const Right(unit));

      final result = await OpenDataExportUseCase(repo, launcher)('e-1');

      expect(result.isRight(), isTrue);
      verify(() => launcher.open(link)).called(1);
    });

    test('a link the system cannot open is a failure', () async {
      when(() => repo.downloadLink(any())).thenAnswer((_) async => Right(link));
      when(() => launcher.open(any())).thenAnswer(
        (_) async => const Left(LinkNotOpenedFailure(source: 'launcher')),
      );

      final failure = (await OpenDataExportUseCase(repo, launcher)('e-1'))
          .swap()
          .toOption()
          .toNullable();

      expect(failure, isA<LinkNotOpenedFailure>());
    });

    test('an expired export fails without opening anything', () async {
      when(() => repo.downloadLink(any())).thenAnswer(
        (_) async => const Left(
          BackendFailure(
            source: 't',
            message: 'x',
            details: FailureDetails(
              statusCode: 410,
              errorCode: 'DATA_EXPORT_EXPIRED',
            ),
          ),
        ),
      );

      final result = await OpenDataExportUseCase(repo, launcher)('e-1');

      expect(result.isLeft(), isTrue);
      verifyNever(() => launcher.open(any()));
    });
  });
}
