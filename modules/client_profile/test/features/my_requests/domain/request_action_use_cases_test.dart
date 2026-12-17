// The actions of a request that send something (BRQ-02 S8 step 4, BRQ-05 AC15,
// BRQ-11): true means "the request changed, read it again".
import 'package:client_profile/src/common/domain/data_export_downloader.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/cancel_request_use_case.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/download_request_export_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockCanceller extends Mock implements JoinRequestCanceller {}

class _MockDownloader extends Mock implements DataExportDownloader {}

BackendFailure _refused(String code, {int statusCode = 409}) => BackendFailure(
  source: 't',
  message: 'x',
  details: FailureDetails(statusCode: statusCode, errorCode: code),
);

const _offline = NoConnectionFailure(source: 't');

void main() {
  group('CancelRequestUseCase', () {
    late _MockCanceller canceller;
    late CancelRequestUseCase cancel;

    setUp(() {
      canceller = _MockCanceller();
      cancel = CancelRequestUseCase(canceller);
    });

    test('cancels the request of the event and reloads the request', () async {
      when(() => canceller.cancel(any()))
          .thenAnswer((_) async => const Right(unit));

      final result = await cancel('ev-1');

      expect(result, const Right<Failure, bool>(true));
      verify(() => canceller.cancel('ev-1')).called(1);
    });

    test('a request that is no longer pending reloads, not an error', () async {
      for (final code in [
        'JOIN_REQUEST_NOT_PENDING',
        'JOIN_REQUEST_NOT_FOUND',
      ]) {
        when(
          () => canceller.cancel(any()),
        ).thenAnswer((_) async => Left(_refused(code)));

        expect(
          await cancel('ev-1'),
          const Right<Failure, bool>(true),
          reason: code,
        );
      }
    });

    test('any other failure stays a failure', () async {
      for (final failure in [
        _offline,
        _refused('EVENT_NOT_FOUND', statusCode: 404),
      ]) {
        when(
          () => canceller.cancel(any()),
        ).thenAnswer((_) async => Left(failure));

        expect(await cancel('ev-1'), Left<Failure, bool>(failure));
      }
    });
  });

  group('DownloadRequestExportUseCase', () {
    late _MockDownloader downloader;
    late DownloadRequestExportUseCase download;

    setUp(() {
      downloader = _MockDownloader();
      download = DownloadRequestExportUseCase(downloader);
    });

    test('opens the link of the export and changes nothing', () async {
      when(
        () => downloader.download(any()),
      ).thenAnswer((_) async => const Right(unit));

      final result = await download('e-1');

      expect(result, const Right<Failure, bool>(false));
      verify(() => downloader.download('e-1')).called(1);
    });

    test('an expired or not ready export reloads the request', () async {
      for (final code in ['DATA_EXPORT_EXPIRED', 'DATA_EXPORT_NOT_READY']) {
        when(
          () => downloader.download(any()),
        ).thenAnswer((_) async => Left(_refused(code, statusCode: 410)));

        expect(
          await download('e-1'),
          const Right<Failure, bool>(true),
          reason: code,
        );
      }
    });

    test('any other failure stays a failure', () async {
      for (final failure in [
        _offline,
        _refused('DATA_EXPORT_NOT_FOUND', statusCode: 404),
      ]) {
        when(
          () => downloader.download(any()),
        ).thenAnswer((_) async => Left(failure));

        expect(await download('e-1'), Left<Failure, bool>(failure));
      }
    });
  });
}
