import 'package:client_auth/src/features/app_update/data/api/app_config_api.dart';
import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/data/repositories/app_config_repository_impl.dart';
import 'package:client_auth/src/features/app_update/data/storage/local_app_update_dismissal_store.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_version_gate.dart';
import 'package:client_auth/src/features/app_update/domain/failures/app_update_storage_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements AppConfigRemoteDataSource {}

class _MockStorage extends Mock implements LocalStorage {}

const _storeUrl = 'https://store.example/app';

Map<String, Object?> _gate(String update, {String? storeUrl}) => {
  'platform': 'ios',
  'latest_version': '1.4.0',
  'minimum_version': '1.2.0',
  'update': update,
  'store_url': storeUrl,
};

AppConfigResponse _response(String update) => AppConfigResponse.fromJson({
  'version_gate': _gate(update, storeUrl: _storeUrl),
});

DioException _dioError(int status) {
  final request = RequestOptions(path: '/v1/app-config');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: <String, dynamic>{
        'message': 'x',
        'code': status,
        'details': <String, dynamic>{'status_code': status},
      },
    ),
  );
}

void main() {
  group('AppConfigRepositoryImpl', () {
    late _MockRemote remote;
    late AppConfigRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = AppConfigRepositoryImpl(remote);
    });

    for (final (update, kind) in [
      ('none', AppUpdateKind.none),
      ('optional', AppUpdateKind.optional),
      ('mandatory', AppUpdateKind.mandatory),
      // Never block on a value this client does not know.
      ('required_soon', AppUpdateKind.none),
    ]) {
      test('maps update "$update" to $kind', () async {
        when(() => remote.getConfig())
            .thenAnswer((_) async => _response(update));

        final result = await repository.versionGate();

        expect(
          result.getOrElse(() => null),
          AppVersionGate(
            kind: kind,
            latestVersion: '1.4.0',
            storeUrl: _storeUrl,
          ),
        );
      });
    }

    test('the full contract response decodes, extra keys included', () {
      final response = AppConfigResponse.fromJson({
        'version_gate': {..._gate('optional'), 'added_later': true},
        'limits': {'otp_code_length': 6, 'added_later': 1},
        'fetched_at': '2026-11-28T10:00:00Z',
        'added_later': {'x': 1},
      });

      expect(response.versionGate?.update, 'optional');
      expect(response.versionGate?.storeUrl, isNull);
    });

    test('no version gate maps to null', () async {
      when(() => remote.getConfig())
          .thenAnswer((_) async => const AppConfigResponse(versionGate: null));

      final result = await repository.versionGate();

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw StateError('left')), isNull);
    });

    test('a missing module (404) is a failure', () async {
      when(() => remote.getConfig()).thenThrow(_dioError(404));

      final failure = (await repository.versionGate()).swap().getOrElse(
        () => throw StateError('right'),
      );

      expect(failure, isA<BackendFailure>());
      expect(failure.details?.statusCode, 404);
    });

    test('a rate limit (429) is a failure', () async {
      when(() => remote.getConfig()).thenThrow(_dioError(429));

      final failure = (await repository.versionGate()).swap().getOrElse(
        () => throw StateError('right'),
      );

      expect(failure, isA<BackendFailure>());
      expect(failure.details?.statusCode, 429);
    });

    test('a malformed response is an invalid response', () async {
      for (final error in [const FormatException('bad'), TypeError()]) {
        when(() => remote.getConfig()).thenThrow(error);

        expect(
          (await repository.versionGate()).swap().getOrElse(
            () => throw StateError('right'),
          ),
          isA<InvalidResponseFailure>(),
        );
      }
    });
  });

  group('LocalAppUpdateDismissalStore', () {
    late _MockStorage storage;
    late Map<String, String> values;
    late LocalAppUpdateDismissalStore store;

    setUp(() {
      storage = _MockStorage();
      values = {};
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((i) async {
        values[i.namedArguments[#key] as String] =
            i.namedArguments[#value] as String;
      });
      when(() => storage.read(key: any(named: 'key')))
          .thenAnswer((i) async => values[i.namedArguments[#key] as String]);
      store = LocalAppUpdateDismissalStore(storage);
    });

    test('keeps the dismissed version under its key', () async {
      expect(await store.read(), const Right<Failure, String?>(null));
      expect(await store.write('1.4.0'), const Right<Failure, Unit>(unit));

      expect(values, {LocalAppUpdateDismissalStore.key: '1.4.0'});
      expect(await store.read(), const Right<Failure, String?>('1.4.0'));
    });

    test('a failed write is still remembered for this run', () async {
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) => Future<void>.error(Exception('disk')));

      expect(
        (await store.write('1.4.0')).swap().toOption().toNullable(),
        isA<AppUpdateStorageFailure>(),
      );

      expect(await store.read(), const Right<Failure, String?>('1.4.0'));
    });
  });
}
