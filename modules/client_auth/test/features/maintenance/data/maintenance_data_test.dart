import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/common/data/models/app_config_model/app_config_model.dart';
import 'package:client_auth/src/common/data/models/maintenance_window_model/maintenance_window_model.dart';
import 'package:client_auth/src/common/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/common/domain/failures/app_update_storage_failure.dart';
import 'package:client_auth/src/features/maintenance/data/datasources/maintenance_local_data_source.dart';
import 'package:client_auth/src/features/maintenance/data/repositories/maintenance_dismissal_repository_impl.dart';
import 'package:client_auth/src/features/maintenance/data/repositories/maintenance_repository_impl.dart';
import 'package:client_test_support/src/client_auth/sample/sample_app_config_data_source.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements AppConfigRemoteDataSource {}

class _MockStorage extends Mock implements LocalStorage {}

AppConfigModel _config([MaintenanceWindowModel? maintenance]) =>
    AppConfigModel(maintenance: maintenance);

void main() {
  group('MaintenanceRepositoryImpl', () {
    late _MockRemote remote;
    late MaintenanceRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = MaintenanceRepositoryImpl(remote);
    });

    test('maps the window to UTC', () async {
      when(() => remote.getConfig(force: any(named: 'force'))).thenAnswer(
        (_) async => _config(
          MaintenanceWindowModel(
            startsAt: DateTime.parse('2026-12-01T20:00:00+05:00'),
            endsAt: DateTime.parse('2026-12-01T22:00:00+05:00'),
          ),
        ),
      );
      final window = (await repository.window()).toOption().toNullable();
      expect(window?.startsAt, DateTime.utc(2026, 12, 1, 15));
      expect(window?.endsAt, DateTime.utc(2026, 12, 1, 17));
    });

    test('no field, or an empty window, is no window', () async {
      when(() => remote.getConfig(force: any(named: 'force')))
          .thenAnswer((_) async => _config());
      expect((await repository.window()).toOption().toNullable(), isNull);
      when(() => remote.getConfig(force: any(named: 'force'))).thenAnswer(
        (_) async => _config(
          MaintenanceWindowModel(
            startsAt: DateTime.utc(2026, 12, 1, 20),
            endsAt: DateTime.utc(2026, 12, 1, 20),
          ),
        ),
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

  group('SampleAppConfigDataSource maintenance', () {
    final now = DateTime.utc(2026, 12, 1, 10);

    Future<Either<Failure, MaintenanceWindow?>> windowOf(
      SampleAppState state,
    ) => withClock(Clock.fixed(now), () {
      final source = SampleAppConfigDataSource()..state = state;
      return MaintenanceRepositoryImpl(source).window();
    });

    test('normal has no window', () async {
      expect(
        (await windowOf(SampleAppState.normal)).toOption().toNullable(),
        isNull,
      );
    });

    test('maintenanceSoon starts later', () async {
      final window = (await windowOf(
        SampleAppState.maintenanceSoon,
      )).toOption().toNullable();

      expect(window?.startsAt.isAfter(now), isTrue);
    });

    test('maintenanceNow has started and not ended', () async {
      final window = (await windowOf(
        SampleAppState.maintenanceNow,
      )).toOption().toNullable();

      expect(window?.startsAt.isBefore(now), isTrue);
      expect(window?.endsAt.isAfter(now), isTrue);
    });
  });

  test(
    'a dismissal that cannot be stored is a failure',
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
      final store = MaintenanceDismissalRepositoryImpl(
        MaintenanceLocalDataSourceImpl(storage),
      );
      expect(
        (await store.write('k')).swap().toOption().toNullable(),
        isA<AppUpdateStorageFailure>(),
      );
    },
  );
}
