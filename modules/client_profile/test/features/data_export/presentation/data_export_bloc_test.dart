import 'dart:async';

import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/open_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/request_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/presentation/blocs/data_export/data_export_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/export_fixtures.dart';

class _MockLoad extends Mock implements LoadDataExportUseCase {}

class _MockRequest extends Mock implements RequestDataExportUseCase {}

class _MockOpen extends Mock implements OpenDataExportUseCase {}

void main() {
  late _MockLoad load;
  late _MockRequest request;
  late _MockOpen open;
  late DataExportBloc bloc;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    load = _MockLoad();
    request = _MockRequest();
    open = _MockOpen();
    when(() => load(any())).thenAnswer((_) async => const Right(null));
    bloc = DataExportBloc(load, request, open);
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
  });

  test('a request shows the export as preparing', () async {
    when(
      () => request(any()),
    ).thenAnswer((_) async => Right(exportOf(DataExportStatus.preparing)));
    await opened();

    bloc.add(const DataExportEvent.requested());
    await settle();

    expect(bloc.state.export?.status, DataExportStatus.preparing);
    expect(bloc.state.working, isFalse);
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
    expect(bloc.state.working, isFalse);
  });

  test('download opens the ready export only', () async {
    when(() => open(any())).thenAnswer((_) async => const Right(unit));
    await opened();
    bloc.add(const DataExportEvent.downloadRequested());
    await settle();
    verifyNever(() => open(any()));

    when(
      () => load(any()),
    ).thenAnswer((_) async => Right(exportOf(DataExportStatus.ready)));
    await opened();
    bloc.add(const DataExportEvent.downloadRequested());
    await settle();

    verify(() => open('e-1')).called(1);
    expect(bloc.state.failureSerial, 0);
  });

  test('an expired link reloads the status and says so', () async {
    when(
      () => load(any()),
    ).thenAnswer((_) async => Right(exportOf(DataExportStatus.ready)));
    when(() => open(any())).thenAnswer(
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
    await opened();
    when(
      () => load(any()),
    ).thenAnswer((_) async => Right(exportOf(DataExportStatus.expired)));

    bloc.add(const DataExportEvent.downloadRequested());
    await settle();
    await settle();

    expect(bloc.state.export?.status, DataExportStatus.expired);
    expect(bloc.state.failureSerial, 1);
  });

  test('a failed load shows the error; started again retries', () async {
    when(
      () => load(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    await opened();
    expect(bloc.state.loadStatus, isA<ErrorStateStatus>());

    when(() => load(any())).thenAnswer((_) async => const Right(null));
    await opened();
    expect(bloc.state.loadStatus, isA<SuccessStateStatus>());
  });

  test('a retry keeps the failure while it loads; success clears it', () async {
    when(
      () => load(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    await opened();

    final pending = Completer<Either<Failure, DataExport?>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    await opened();
    expect(bloc.state.loadStatus.isLoading, isTrue);
    expect(bloc.state.loadFailure, isA<NoConnectionFailure>());

    pending.complete(const Right(null));
    await settle();
    expect(bloc.state.loadFailure, isNull);
  });
}
