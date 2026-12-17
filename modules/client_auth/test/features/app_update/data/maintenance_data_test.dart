import 'dart:typed_data';

import 'package:client_auth/src/features/app_update/data/api/app_config_api.dart';
import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/data/repositories/maintenance_repository_impl.dart';
import 'package:client_auth/src/features/app_update/data/storage/local_maintenance_dismissal_store.dart';
import 'package:client_auth/src/features/app_update/domain/failures/app_update_storage_failure.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _CountingAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    return ResponseBody.fromString(
      '{"version_gate": null}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _MockRemote extends Mock implements AppConfigRemoteDataSource {}

class _MockStorage extends Mock implements LocalStorage {}

AppConfigResponse _response([Map<String, Object?>? maintenance]) =>
    AppConfigResponse.fromJson({
      'version_gate': null,
      'maintenance': ?maintenance,
    });

void main() {
  group('AppConfigRemoteDataSourceImpl cache', () {
    late _CountingAdapter adapter;
    late AppConfigRemoteDataSourceImpl source;
    final start = DateTime.utc(2026, 12, 1, 10);

    setUp(() {
      adapter = _CountingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'http://x'))
        ..httpClientAdapter = adapter;
      source = AppConfigRemoteDataSourceImpl(AppConfigApi(dio));
    });

    test('reuses an answer for 5 min, force and expiry read again', () async {
      await withClock(Clock.fixed(start), source.getConfig);
      await withClock(
        Clock.fixed(start.add(const Duration(minutes: 4))),
        source.getConfig,
      );
      expect(adapter.calls, 1);
      await withClock(
        Clock.fixed(start.add(const Duration(minutes: 4))),
        () => source.getConfig(force: true),
      );
      await withClock(
        Clock.fixed(start.add(const Duration(minutes: 10))),
        source.getConfig,
      );
      expect(adapter.calls, 3);
    });

    test('concurrent calls share one request', () async {
      await Future.wait([source.getConfig(), source.getConfig()]);
      expect(adapter.calls, 1);
    });
  });

  group('MaintenanceRepositoryImpl', () {
    late _MockRemote remote;
    late MaintenanceRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = MaintenanceRepositoryImpl(remote);
    });

    test('maps the window to UTC', () async {
      when(() => remote.getConfig(force: any(named: 'force'))).thenAnswer(
        (_) async => _response({
          'starts_at': '2026-12-01T20:00:00+05:00',
          'ends_at': '2026-12-01T22:00:00+05:00',
        }),
      );
      final window = (await repository.window()).toOption().toNullable();
      expect(window?.startsAt, DateTime.utc(2026, 12, 1, 15));
      expect(window?.endsAt, DateTime.utc(2026, 12, 1, 17));
    });

    test('no field, or an empty window, is no window', () async {
      when(() => remote.getConfig(force: any(named: 'force')))
          .thenAnswer((_) async => _response());
      expect((await repository.window()).toOption().toNullable(), isNull);
      when(() => remote.getConfig(force: any(named: 'force'))).thenAnswer(
        (_) async => _response({
          'starts_at': '2026-12-01T20:00:00Z',
          'ends_at': '2026-12-01T20:00:00Z',
        }),
      );
      final result = await repository.window();
      expect(result.isRight(), isTrue);
      expect(result.toOption().toNullable(), isNull);
    });

    test('a failing read is a failure', () async {
      when(() => remote.getConfig(force: any(named: 'force')))
          .thenThrow(StateError('bad'));
      expect((await repository.window()).isLeft(), isTrue);
    });
  });

  test(
    'dismissal store keeps the key in memory when the write fails',
    () async {
      final storage = _MockStorage();
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async => throw Exception('disk'));
      when(() => storage.read(key: any(named: 'key')))
          .thenAnswer((_) async => null);
      final store = LocalMaintenanceDismissalStore(storage);
      expect(
        (await store.write('k')).swap().toOption().toNullable(),
        isA<AppUpdateStorageFailure>(),
      );
      expect(await store.read(), const Right<Failure, String?>('k'));
    },
  );
}
