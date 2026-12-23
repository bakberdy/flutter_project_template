import 'package:client_profile/src/common/data/datasources/data_export_id_local_data_source.dart';
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/data_export/data/models/data_export_model/data_export_model.dart';
import 'package:client_profile/src/features/data_export/data/repositories/data_export_repository_impl.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements DataExportRemoteDataSource {}

class _MockIdLocalDataSource extends Mock
    implements DataExportIdLocalDataSource {}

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
  late _MockIdLocalDataSource store;
  late DataExportRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    store = _MockIdLocalDataSource();
    repository = DataExportRepositoryImpl(remote, store);
    when(() => store.write(any())).thenAnswer((_) async {});
    when(store.clear).thenAnswer((_) async {});
  });

  test('without a stored export there is nothing to read', () async {
    when(store.read).thenAnswer((_) async => null);

    final result = await repository.current();

    expect(result.isRight(), isTrue);
    expect(result.toOption().toNullable(), isNull);
    verifyNever(() => remote.get(any()));
  });

  test('the stored export is read again and mapped', () async {
    when(store.read).thenAnswer((_) async => 'e-1');
    when(() => remote.get('e-1'))
        .thenAnswer((_) async => _response(DataExportStatus.ready));

    final export = (await repository.current()).toOption().toNullable();

    expect(export?.status, DataExportStatus.ready);
    expect(export?.dueOn, DateTime.utc(2026, 12, 21));
    expect(export?.linkExpiresAt, DateTime.utc(2026, 12, 6, 15));
    expect(export?.nextRequestAvailableAt, DateTime.utc(2026, 11, 30, 10));
  });

  test('an export the data source does not know is forgotten', () async {
    when(store.read).thenAnswer((_) async => 'e-1');
    when(
      () => remote.get(any()),
    ).thenThrow(_backend(404, 'DATA_EXPORT_NOT_FOUND'));

    final result = await repository.current();

    expect(result.toOption().toNullable(), isNull);
    verify(store.clear).called(1);
  });

  test('an unknown export that cannot be forgotten is no failure', () async {
    when(store.read).thenAnswer((_) async => 'e-1');
    when(
      () => remote.get(any()),
    ).thenThrow(_backend(404, 'DATA_EXPORT_NOT_FOUND'));
    when(store.clear).thenThrow(Exception('storage'));

    final result = await repository.current();

    expect(result.isRight(), isTrue);
    expect(result.toOption().toNullable(), isNull);
  });

  test('another error is a failure and the id stays', () async {
    when(store.read).thenAnswer((_) async => 'e-1');
    when(() => remote.get(any())).thenThrow(_backend(503, 'DEPENDENCY'));

    expect((await repository.current()).isLeft(), isTrue);
    verifyNever(store.clear);
  });

  test('an unreadable store is a failure', () async {
    when(store.read).thenThrow(Exception('storage'));

    expect((await repository.current()).isLeft(), isTrue);
    verifyNever(() => remote.get(any()));
  });

  test('a request returns the export and stores nothing', () async {
    when(() => remote.request())
        .thenAnswer((_) async => _response(DataExportStatus.preparing));

    final export = (await repository.request()).toOption().toNullable();

    expect(export?.status, DataExportStatus.preparing);
    verifyNever(() => store.write(any()));
  });

  test('a remembered export is stored by its id', () async {
    expect((await repository.remember('e-1')).isRight(), isTrue);

    verify(() => store.write('e-1')).called(1);
  });

  test('an id that cannot be stored is a failure', () async {
    when(() => store.write(any())).thenThrow(Exception('storage'));

    expect((await repository.remember('e-1')).isLeft(), isTrue);
  });

  test('a forgotten export is removed from the store', () async {
    expect((await repository.forget()).isRight(), isTrue);

    verify(store.clear).called(1);
  });

  test('an id that cannot be removed is a failure', () async {
    when(store.clear).thenThrow(Exception('storage'));

    expect((await repository.forget()).isLeft(), isTrue);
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
