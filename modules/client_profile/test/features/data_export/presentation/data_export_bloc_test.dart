import 'dart:async';

import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export_download.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/can_request_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/download_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/request_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/presentation/blocs/data_export/data_export_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/export_fixtures.dart';

class _MockLoad extends Mock implements LoadDataExportUseCase {}

class _MockRequest extends Mock implements RequestDataExportUseCase {}

class _MockDownload extends Mock implements DownloadDataExportUseCase {}

void main() {
  late _MockLoad load;
  late _MockRequest request;
  late _MockDownload download;
  late DataExportBloc bloc;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(exportOf(DataExportStatus.ready));
  });

  setUp(() {
    load = _MockLoad();
    request = _MockRequest();
    download = _MockDownload();
    when(() => load(any())).thenAnswer((_) async => const Right(null));
    bloc = DataExportBloc(
      load,
      request,
      download,
      CanRequestDataExportUseCase(),
    );
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> opened() async {
    bloc.add(const DataExportEvent.started());
    await settle();
  }

  test('with no export the screen offers a request', () async {
    await opened();

    expect(bloc.state.loadStatus, isA<SuccessStateStatus>());
    expect(bloc.state.export, isNull);
    expect(bloc.state.requestButton, ButtonStatus.enabled);
  });

  test('an expired copy in its cooldown disables a new request', () async {
    when(() => load(any())).thenAnswer(
      (_) async => Right(
        exportOf(
          DataExportStatus.expired,
          nextRequestAvailableAt: DateTime.now().add(const Duration(hours: 1)),
        ),
      ),
    );
    await opened();

    expect(bloc.state.requestButton, ButtonStatus.disabled);
  });

  test('a request shows the export as preparing', () async {
    when(
      () => request(any()),
    ).thenAnswer((_) async => Right(exportOf(DataExportStatus.preparing)));
    await opened();

    bloc.add(const DataExportEvent.requested());
    await settle();

    expect(bloc.state.export?.status, DataExportStatus.preparing);
    // A copy is being prepared: no second request.
    expect(bloc.state.requestButton, ButtonStatus.disabled);
  });

  test('a failed request keeps the screen and reports the failure', () async {
    when(
      () => request(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    await opened();

    bloc.add(const DataExportEvent.requested());
    await settle();

    expect(bloc.state.export, isNull);
    expect(bloc.state.failureSerial, 1);
    expect(bloc.state.requestButton, ButtonStatus.enabled);
  });

  test('download shows the export the use case returns', () async {
    final ready = exportOf(DataExportStatus.ready);
    when(
      () => load(any()),
    ).thenAnswer((_) async => Right(ready));
    when(
      () => download(any()),
    ).thenAnswer((_) async => Right(DataExportDownload(export: ready)));
    await opened();

    bloc.add(const DataExportEvent.downloadRequested());
    expect(
      (await bloc.stream.first).downloadButton,
      ButtonStatus.loading,
    );
    await settle();

    verify(() => download(ready)).called(1);
    expect(bloc.state.downloadButton, ButtonStatus.enabled);
    expect(bloc.state.failureSerial, 0);
  });

  test('a failed download shows the export returned and says why', () async {
    when(
      () => load(any()),
    ).thenAnswer((_) async => Right(exportOf(DataExportStatus.ready)));
    when(() => download(any())).thenAnswer(
      (_) async => Right(
        DataExportDownload(
          export: exportOf(DataExportStatus.expired),
          failure: const NoConnectionFailure(source: 't'),
        ),
      ),
    );
    await opened();

    bloc.add(const DataExportEvent.downloadRequested());
    await settle();

    expect(bloc.state.export?.status, DataExportStatus.expired);
    expect(bloc.state.failureSerial, 1);
    expect(bloc.state.actionFailure, isA<NoConnectionFailure>());
  });

  test('Retry loads with the failure on screen', () async {
    when(
      () => load(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    await opened();

    final pending = Completer<Either<Failure, DataExport?>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    bloc.add(const DataExportEvent.retried());
    await settle();
    expect(bloc.state.retryButton, ButtonStatus.loading);
    expect(bloc.state.loadStatus, isA<ErrorStateStatus>());

    pending.complete(const Right(null));
    await settle();
    expect(bloc.state.retryButton, ButtonStatus.enabled);
    expect(bloc.state.loadStatus, isA<SuccessStateStatus>());
  });

  test(
    'Request loads while it runs and is enabled again after a failure',
    () async {
      await opened();
      final pending = Completer<Either<Failure, DataExport>>();
      when(() => request(any())).thenAnswer((_) => pending.future);

      bloc.add(const DataExportEvent.requested());
      await settle();
      expect(bloc.state.requestButton, ButtonStatus.loading);

      pending.complete(const Left(NoConnectionFailure(source: 't')));
      await settle();
      expect(bloc.state.requestButton, ButtonStatus.enabled);
    },
  );

  group('Refresh', () {
    test('loads while it runs and shows the export when done', () async {
      await opened();
      final pending = Completer<Either<Failure, DataExport?>>();
      when(() => load(any())).thenAnswer((_) => pending.future);

      bloc.add(const DataExportEvent.refreshed());
      await settle();
      expect(bloc.state.refreshButton, ButtonStatus.loading);

      pending.complete(Right(exportOf(DataExportStatus.ready)));
      await settle();
      expect(bloc.state.refreshButton, ButtonStatus.enabled);
      expect(bloc.state.export?.status, DataExportStatus.ready);
    });

    test('is enabled again after a failure, which is reported', () async {
      await opened();
      when(
        () => load(any()),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

      bloc.add(const DataExportEvent.refreshed());
      await settle();

      expect(bloc.state.refreshButton, ButtonStatus.enabled);
      expect(bloc.state.failureSerial, 1);
    });
  });
}
