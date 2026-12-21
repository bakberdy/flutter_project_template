import 'package:client_profile/src/common/domain/repositories/data_export_id_repository.dart';
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/data_export/data/models/data_export_model/data_export_model.dart';
import 'package:client_profile/src/features/data_export/data/repositories/data_export_repository_impl.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements DataExportRemoteDataSource {}

class _MockStore extends Mock implements DataExportIdRepository {}

DataExportModel _response(DataExportStatus status) => DataExportModel(
  id: 'e-1',
  status: status,
  requestedAt: DateTime.utc(2026, 11, 29, 10),
  dueOn: DateTime.utc(2026, 12, 21),
  nextRequestAvailableAt: DateTime.utc(2026, 11, 30, 10),
  readyAt: status == DataExportStatus.preparing
      ? null
      : DateTime.utc(2026, 11, 29, 15),
  linkExpiresAt: status == DataExportStatus.ready
      ? DateTime.utc(2026, 12, 6, 15)
      : null,
);

DioException _backend(int status, String code) {
  final request = RequestOptions(path: '/data-exports/e-1');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: <String, dynamic>{
        'message': 'x',
        'code': status,
        'details': <String, dynamic>{'statusCode': status, 'errorCode': code},
      },
    ),
  );
}

void main() {
  setUp(useSampleApiErrors);
  late _MockRemote remote;
  late _MockStore store;
  late DataExportRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    store = _MockStore();
    repository = DataExportRepositoryImpl(remote, store);
    when(() => store.write(any())).thenAnswer((_) async => const Right(unit));
    when(store.clear).thenAnswer((_) async => const Right(unit));
  });

  test('without a stored export there is nothing to read', () async {
    when(store.read).thenAnswer((_) async => const Right(null));

    final result = await repository.current();

    expect(result.isRight(), isTrue);
    expect(result.toOption().toNullable(), isNull);
    verifyNever(() => remote.get(any()));
  });

  test('the stored export is read again and mapped', () async {
    when(store.read).thenAnswer((_) async => const Right('e-1'));
    when(() => remote.get('e-1'))
        .thenAnswer((_) async => _response(DataExportStatus.ready));

    final export = (await repository.current()).toOption().toNullable();

    expect(export?.status, DataExportStatus.ready);
    expect(export?.dueOn, DateTime.utc(2026, 12, 21));
    expect(export?.linkExpiresAt, DateTime.utc(2026, 12, 6, 15));
    expect(export?.nextRequestAvailableAt, DateTime.utc(2026, 11, 30, 10));
  });

  test('an export the data source does not know is forgotten', () async {
    when(store.read).thenAnswer((_) async => const Right('e-1'));
    when(
      () => remote.get(any()),
    ).thenThrow(_backend(404, 'DATA_EXPORT_NOT_FOUND'));

    final result = await repository.current();

    expect(result.toOption().toNullable(), isNull);
    verify(store.clear).called(1);
  });

  test('another error is a failure and the id stays', () async {
    when(store.read).thenAnswer((_) async => const Right('e-1'));
    when(() => remote.get(any())).thenThrow(_backend(503, 'DEPENDENCY'));

    expect((await repository.current()).isLeft(), isTrue);
    verifyNever(store.clear);
  });

  test('an unreadable store is a failure', () async {
    when(store.read).thenAnswer(
      (_) async => const Left(UnknownFailure(source: 'test')),
    );

    expect((await repository.current()).isLeft(), isTrue);
    verifyNever(() => remote.get(any()));
  });

  test('a request whose id cannot be stored is a failure', () async {
    when(() => remote.request())
        .thenAnswer((_) async => _response(DataExportStatus.preparing));
    when(() => store.write(any())).thenAnswer(
      (_) async => const Left(UnknownFailure(source: 'test')),
    );

    expect((await repository.request()).isLeft(), isTrue);
  });

  test('a request stores the id of the export it returns', () async {
    when(() => remote.request())
        .thenAnswer((_) async => _response(DataExportStatus.preparing));

    final export = (await repository.request()).toOption().toNullable();

    expect(export?.status, DataExportStatus.preparing);
    verify(() => store.write('e-1')).called(1);
  });

  test('the download link is the link the data source gives', () async {
    when(() => remote.downloadLink('e-1')).thenAnswer(
      (_) async => Uri.parse('https://files.example/e.json?sig=1'),
    );

    final link = (await repository.downloadLink('e-1')).toOption().toNullable();

    expect(link, Uri.parse('https://files.example/e.json?sig=1'));
  });

  test('an expired export reports its code', () async {
    when(
      () => remote.downloadLink(any()),
    ).thenThrow(_backend(410, 'DATA_EXPORT_EXPIRED'));

    final failure = (await repository.downloadLink('e-1'))
        .swap()
        .toOption()
        .toNullable();

    expect(failure?.details?.errorCode, 'DATA_EXPORT_EXPIRED');
  });
}
