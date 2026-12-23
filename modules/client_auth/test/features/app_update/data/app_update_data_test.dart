import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/common/data/models/app_config_model/app_config_model.dart';
import 'package:client_auth/src/common/data/models/app_version_gate_model/app_version_gate_model.dart';
import 'package:client_auth/src/common/domain/entities/app_version_gate.dart';
import 'package:client_auth/src/common/domain/failures/app_update_storage_failure.dart';
import 'package:client_auth/src/features/app_update/data/datasources/app_update_local_data_source.dart';
import 'package:client_auth/src/features/app_update/data/repositories/app_config_repository_impl.dart';
import 'package:client_auth/src/features/app_update/data/repositories/app_update_dismissal_repository_impl.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements AppConfigRemoteDataSource {}

class _MockStorage extends Mock implements LocalStorage {}

const _storeUrl = 'https://store.example/app';

AppConfigModel _config(AppUpdateKind update) => AppConfigModel(
  versionGate: AppVersionGateModel(
    kind: update,
    latestVersion: '1.4.0',
    storeUrl: _storeUrl,
  ),
);

DioException _dioError(int status) {
  final request = RequestOptions(path: '/app-config');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: <String, dynamic>{
        'message': 'x',
        'code': status,
        'details': <String, dynamic>{'statusCode': status},
      },
    ),
  );
}

void main() {
  setUp(useSampleApiErrors);
  group('AppConfigRepositoryImpl', () {
    late _MockRemote remote;
    late AppConfigRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = AppConfigRepositoryImpl(remote);
    });

    for (final (update, kind) in [
      (AppUpdateKind.none, AppUpdateKind.none),
      (AppUpdateKind.optional, AppUpdateKind.optional),
      (AppUpdateKind.mandatory, AppUpdateKind.mandatory),
    ]) {
      test('maps update "${update.name}" to $kind', () async {
        when(() => remote.getConfig()).thenAnswer((_) async => _config(update));

        final result = await repository.versionGate();

        expect(
          result.getOrElse(() => null),
          AppVersionGateModel(
            kind: kind,
            latestVersion: '1.4.0',
            storeUrl: _storeUrl,
          ),
        );
      });
    }

    test('no version gate maps to null', () async {
      when(() => remote.getConfig())
          .thenAnswer((_) async => const AppConfigModel());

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

  group('SampleAppConfigDataSource', () {
    final source = SampleAppConfigDataSource();

    for (final (state, kind) in [
      (SampleAppState.normal, null),
      (SampleAppState.optionalUpdate, AppUpdateKind.optional),
      (SampleAppState.requiredUpdate, AppUpdateKind.mandatory),
    ]) {
      test('${state.name} answers the matching version gate', () async {
        source.state = state;

        final config = await source.getConfig();

        expect(config.versionGate?.kind, kind);
        expect(config.maintenance, isNull);
      });
    }

    test('the repository reads the required update as mandatory', () async {
      source.state = SampleAppState.requiredUpdate;

      final gate = (await AppConfigRepositoryImpl(
        source,
      ).versionGate()).getOrElse(() => null);

      expect(gate?.kind, AppUpdateKind.mandatory);
    });

    test('a configured answer wins over the state', () async {
      source
        ..state = SampleAppState.requiredUpdate
        ..config = const AppConfigModel();

      expect((await source.getConfig()).versionGate, isNull);
    });

    test('a queued failure reaches the repository', () async {
      source
        ..config = null
        ..behavior.failNext(
          SampleAppConfigDataSource.getConfigOp,
          statusCode: 503,
          errorCode: 'SERVICE_UNAVAILABLE',
        );

      final failure = (await AppConfigRepositoryImpl(
        source,
      ).versionGate()).swap().getOrElse(() => throw StateError('right'));

      expect(failure, isA<BackendFailure>());
      expect(failure.details?.statusCode, 503);
    });
  });

  group('AppUpdateDismissalRepositoryImpl', () {
    late _MockStorage storage;
    late Map<String, String> values;
    late AppUpdateDismissalRepositoryImpl store;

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
      store = AppUpdateDismissalRepositoryImpl(
        AppUpdateLocalDataSourceImpl(storage),
      );
    });

    test('keeps the dismissed version under its key', () async {
      expect(await store.read(), const Right<Failure, String?>(null));
      expect(await store.write('1.4.0'), const Right<Failure, Unit>(unit));

      expect(values, {AppUpdateLocalDataSourceImpl.key: '1.4.0'});
      expect(await store.read(), const Right<Failure, String?>('1.4.0'));
    });

    test('a failed write is a failure', () async {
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
    });
  });
}
