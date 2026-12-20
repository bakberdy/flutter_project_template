import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export_download.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/download_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/open_data_export_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/export_fixtures.dart';

class _MockOpen extends Mock implements OpenDataExportUseCase {}

class _MockLoad extends Mock implements LoadDataExportUseCase {}

Failure _failure(String code) => BackendFailure(
  source: 't',
  message: 'x',
  details: FailureDetails(statusCode: 410, errorCode: code),
);

void main() {
  late _MockOpen open;
  late _MockLoad load;
  late DownloadDataExportUseCase useCase;
  final ready = exportOf(DataExportStatus.ready);

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    open = _MockOpen();
    load = _MockLoad();
    useCase = DownloadDataExportUseCase(open, load);
  });

  Future<DataExportDownload?> run(DataExport export) async =>
      (await useCase(export)).toOption().toNullable();

  test('a ready export opens', () async {
    when(() => open(any())).thenAnswer((_) async => const Right(unit));

    expect(await run(ready), DataExportDownload(export: ready));
    verify(() => open('e-1')).called(1);
  });

  test('an export that is not ready opens nothing', () async {
    final preparing = exportOf(DataExportStatus.preparing);

    expect(await run(preparing), DataExportDownload(export: preparing));
    verifyNever(() => open(any()));
  });

  test('an expired link reads the export again and says why', () async {
    final failure = _failure('DATA_EXPORT_EXPIRED');
    final expired = exportOf(DataExportStatus.expired);
    when(() => open(any())).thenAnswer((_) async => Left(failure));
    when(() => load(any())).thenAnswer((_) async => Right(expired));

    expect(
      await run(ready),
      DataExportDownload(export: expired, failure: failure),
    );
  });

  test('a read that fails keeps the export shown', () async {
    final failure = _failure('DATA_EXPORT_NOT_READY');
    when(() => open(any())).thenAnswer((_) async => Left(failure));
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );

    expect(
      await run(ready),
      DataExportDownload(export: ready, failure: failure),
    );
  });

  test('any other failure is told without reading again', () async {
    const failure = NoConnectionFailure(source: 't');
    when(() => open(any())).thenAnswer((_) async => const Left(failure));

    expect(
      await run(ready),
      DataExportDownload(export: ready, failure: failure),
    );
    verifyNever(() => load(any()));
  });
}
