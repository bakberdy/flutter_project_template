import 'package:client_profile/src/features/data_export/data/api/data_export_api.dart';
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/data_export/data/repositories/data_export_repository_impl.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements DataExportRemoteDataSource {}

class _MockStore extends Mock implements DataExportIdStore {}

UserDataExportResponse _response(String status) =>
    UserDataExportResponse.fromJson({
      'export_id': 'e-1',
      'status': status,
      'requested_at': '2026-11-29T10:00:00Z',
      'due_on': '2026-12-21',
      'ready_at': status == 'preparing' ? null : '2026-11-29T15:00:00Z',
      'link_expires_at': status == 'ready' ? '2026-12-06T15:00:00Z' : null,
      'next_request_available_at': '2026-11-30T10:00:00Z',
    });

DioException _backend(int status, String code) {
  final request = RequestOptions(path: '/v1/users/me/data-exports/e-1');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: <String, dynamic>{
        'message': 'x',
        'code': status,
        'details': <String, dynamic>{'status_code': status, 'error_code': code},
      },
    ),
  );
}

void main() {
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
    when(() => remote.get('e-1')).thenAnswer((_) async => _response('ready'));

    final export = (await repository.current()).toOption().toNullable();

    expect(export?.status, DataExportStatus.ready);
    expect(export?.dueOn, DateTime.parse('2026-12-21'));
    expect(export?.linkExpiresAt, DateTime.utc(2026, 12, 6, 15));
    expect(export?.nextRequestAvailableAt, DateTime.utc(2026, 11, 30, 10));
  });

  test('an export the server no longer knows is forgotten', () async {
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
        .thenAnswer((_) async => _response('preparing'));
    when(() => store.write(any())).thenAnswer(
      (_) async => const Left(UnknownFailure(source: 'test')),
    );

    expect((await repository.request()).isLeft(), isTrue);
  });

  test('a request stores the id of the export it returns', () async {
    when(() => remote.request())
        .thenAnswer((_) async => _response('preparing'));

    final export = (await repository.request()).toOption().toNullable();

    expect(export?.status, DataExportStatus.preparing);
    verify(() => store.write('e-1')).called(1);
  });

  test('the download link is the fresh signed URL', () async {
    when(() => remote.download('e-1')).thenAnswer(
      (_) async => UserDataExportDownloadResponse.fromJson({
        'url': 'https://files.example/e.json?sig=1',
        'url_expires_at': '2026-11-29T15:05:00Z',
        'size_bytes': 1234,
      }),
    );

    final link = (await repository.downloadLink('e-1')).toOption().toNullable();

    expect(link, Uri.parse('https://files.example/e.json?sig=1'));
  });

  test('a link that is no URL is a failure', () async {
    when(() => remote.download(any())).thenAnswer(
      (_) async => UserDataExportDownloadResponse.fromJson({
        'url': 'not a url',
        'url_expires_at': '2026-11-29T15:05:00Z',
        'size_bytes': 1,
      }),
    );

    expect((await repository.downloadLink('e-1')).isLeft(), isTrue);
  });

  test('an expired export reports its code', () async {
    when(
      () => remote.download(any()),
    ).thenThrow(_backend(410, 'DATA_EXPORT_EXPIRED'));

    final failure = (await repository.downloadLink('e-1'))
        .swap()
        .toOption()
        .toNullable();

    expect(failure?.details?.errorCode, 'DATA_EXPORT_EXPIRED');
  });
}
