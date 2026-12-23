import 'package:client_profile/src/common/domain/link_not_opened_failure.dart';
import 'package:client_profile/src/common/domain/repositories/external_link_repository.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export_download.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/download_data_export_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/export_fixtures.dart';

class _MockRepo extends Mock implements DataExportRepository {}

class _MockLauncher extends Mock implements ExternalLinkRepository {}

final _link = Uri.parse('https://files.example/export.json?sig=1');

Failure _failure(String code) => BackendFailure(
  source: 't',
  message: 'x',
  details: FailureDetails(statusCode: 410, errorCode: code),
);

void main() {
  late _MockRepo repo;
  late _MockLauncher launcher;
  late DownloadDataExportUseCase useCase;
  final ready = exportOf(DataExportStatus.ready);

  setUpAll(() => registerFallbackValue(Uri()));

  setUp(() {
    repo = _MockRepo();
    launcher = _MockLauncher();
    useCase = DownloadDataExportUseCase(repo, launcher);
    when(() => repo.downloadLink(any())).thenAnswer((_) async => Right(_link));
  });

  Future<DataExportDownload?> run(DataExport export) async =>
      (await useCase(export)).toOption().toNullable();

  test('a ready export opens', () async {
    when(() => launcher.open(any())).thenAnswer((_) async => const Right(unit));

    expect(await run(ready), DataExportDownload(export: ready));
    verify(() => repo.downloadLink('e-1')).called(1);
    verify(() => launcher.open(_link)).called(1);
  });

  test('an export that is not ready opens nothing', () async {
    final preparing = exportOf(DataExportStatus.preparing);

    expect(await run(preparing), DataExportDownload(export: preparing));
    verifyNever(() => launcher.open(any()));
  });

  test('an expired link reads the export again and says why', () async {
    final failure = _failure('DATA_EXPORT_EXPIRED');
    final expired = exportOf(DataExportStatus.expired);
    when(() => launcher.open(any())).thenAnswer((_) async => Left(failure));
    when(() => repo.current()).thenAnswer((_) async => Right(expired));

    expect(
      await run(ready),
      DataExportDownload(export: expired, failure: failure),
    );
  });

  test('a read that fails keeps the export shown', () async {
    final failure = _failure('DATA_EXPORT_NOT_READY');
    when(() => launcher.open(any())).thenAnswer((_) async => Left(failure));
    when(() => repo.current()).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );

    expect(
      await run(ready),
      DataExportDownload(export: ready, failure: failure),
    );
  });

  test('any other failure is told without reading again', () async {
    const failure = NoConnectionFailure(source: 't');
    when(() => launcher.open(any()))
        .thenAnswer((_) async => const Left(failure));

    expect(
      await run(ready),
      DataExportDownload(export: ready, failure: failure),
    );
    verifyNever(() => repo.current());
  });

  test('a link the system cannot open is told with the export shown', () async {
    const failure = LinkNotOpenedFailure(source: 'launcher');
    when(() => launcher.open(any()))
        .thenAnswer((_) async => const Left(failure));

    expect(
      await run(ready),
      DataExportDownload(export: ready, failure: failure),
    );
  });

  test('a link that cannot be fetched opens nothing', () async {
    final failure = _failure('DATA_EXPORT_EXPIRED');
    when(() => repo.downloadLink(any())).thenAnswer((_) async => Left(failure));
    final expired = exportOf(DataExportStatus.expired);
    when(() => repo.current()).thenAnswer((_) async => Right(expired));

    expect(
      await run(ready),
      DataExportDownload(export: expired, failure: failure),
    );
    verifyNever(() => launcher.open(any()));
  });

  test('a link that is not https with a host opens nothing', () async {
    const failure = InvalidResponseFailure(source: 'DownloadDataExportUseCase');
    for (final link in [
      'http://files.example/export.json',
      'javascript:alert(1)',
      'intent://files.example/#Intent;scheme=https;package=com.example;end',
      'file:///etc/hosts',
      'exampleapp://open',
      'https:///export.json',
      'https:export.json',
      '//files.example/export.json',
      '',
    ]) {
      when(
        () => repo.downloadLink(any()),
      ).thenAnswer((_) async => Right(Uri.parse(link)));

      expect(
        await run(ready),
        DataExportDownload(export: ready, failure: failure),
        reason: link,
      );
    }
    verifyNever(() => launcher.open(any()));
    verifyNever(() => repo.current());
  });
}
