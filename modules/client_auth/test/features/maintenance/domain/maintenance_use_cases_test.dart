import 'package:client_auth/src/common/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/common/domain/failures/app_update_storage_failure.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_status.dart';
import 'package:client_auth/src/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:client_auth/src/features/maintenance/domain/usecases/dismiss_maintenance_banner_use_case.dart';
import 'package:client_auth/src/features/maintenance/domain/usecases/load_maintenance_use_case.dart';
import 'package:client_auth/src/features/maintenance/domain/usecases/resolve_outage_use_case.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements MaintenanceRepository {}

class _MockDismissalRepository extends Mock
    implements MaintenanceDismissalRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

final _window = MaintenanceWindow(
  startsAt: DateTime.utc(2026, 12, 1, 20),
  endsAt: DateTime.utc(2026, 12, 1, 22),
);

void main() {
  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    final analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    sl.registerSingleton(Analytics([analytics]));
  });

  tearDown(() => sl.unregister<Analytics>());

  group('MaintenanceWindow', () {
    test('notice is due from 24 h before until the end', () {
      expect(_window.isNoticeDue(DateTime.utc(2026, 11, 30, 19)), isFalse);
      expect(_window.isNoticeDue(DateTime.utc(2026, 11, 30, 20)), isTrue);
      expect(_window.isNoticeDue(DateTime.utc(2026, 12, 1, 21)), isTrue);
      expect(_window.isNoticeDue(DateTime.utc(2026, 12, 1, 22)), isFalse);
    });

    test('is active only between start and end', () {
      expect(_window.isActive(DateTime.utc(2026, 12, 1, 19, 59)), isFalse);
      expect(_window.isActive(DateTime.utc(2026, 12, 1, 20)), isTrue);
      expect(_window.isActive(DateTime.utc(2026, 12, 1, 22)), isFalse);
    });
  });

  group('LoadMaintenanceUseCase', () {
    late _MockRepo repo;
    late _MockDismissalRepository store;
    late LoadMaintenanceUseCase useCase;
    // What the Bloc keeps between two reads.
    late MaintenanceWindow? known;
    late String? dismissedKey;

    setUp(() {
      known = null;
      dismissedKey = null;
      repo = _MockRepo();
      store = _MockDismissalRepository();
      when(store.read).thenAnswer((_) async => const Right(null));
      useCase = LoadMaintenanceUseCase(repo, store);
    });

    void answer(MaintenanceWindow? window) =>
        when(() => repo.window(force: any(named: 'force')))
            .thenAnswer((_) async => Right(window));

    Future<Either<Failure, MaintenanceNotice>> at(
      DateTime time, {
      bool force = false,
    }) async {
      final result = await withClock(
        Clock.fixed(time),
        () => useCase(
          LoadMaintenanceParams(
            knownWindow: () => known,
            dismissedKey: () => dismissedKey,
            force: force,
          ),
        ),
      );
      return result.map((status) {
        expect(status.blocking, isFalse);
        known = status.window;
        return status.notice;
      });
    }

    test('no window shows nothing', () async {
      answer(null);
      final result = await at(DateTime.utc(2026, 12));
      expect(
        result.getOrElse(() => throw StateError('x')),
        const MaintenanceNotice.none(),
      );
    });

    test('30 h before shows nothing, 23 h before shows the banner', () async {
      answer(_window);
      expect(
        (await at(DateTime.utc(2026, 11, 30, 14))).toOption().toNullable(),
        const MaintenanceNotice.none(),
      );
      expect(
        (await at(DateTime.utc(2026, 11, 30, 21))).toOption().toNullable(),
        MaintenanceNotice.banner(_window),
      );
    });

    test('a dismissed window stays hidden, a different one shows', () async {
      answer(_window);
      when(store.read).thenAnswer((_) async => Right(_window.key));
      expect(
        (await at(DateTime.utc(2026, 12, 1, 21))).toOption().toNullable(),
        const MaintenanceNotice.none(),
      );
      final other = MaintenanceWindow(
        startsAt: DateTime.utc(2026, 12, 8, 20),
        endsAt: DateTime.utc(2026, 12, 8, 22),
      );
      answer(other);
      expect(
        (await at(DateTime.utc(2026, 12, 8, 21))).toOption().toNullable(),
        MaintenanceNotice.banner(other),
      );
    });

    test(
      'a failure keeps the window; once it ended the answer is none',
      () async {
        answer(_window);
        await at(DateTime.utc(2026, 12, 1, 21));
        when(
          () => repo.window(force: any(named: 'force')),
        ).thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));
        expect(
          (await at(DateTime.utc(2026, 12, 1, 21), force: true)).isLeft(),
          isTrue,
        );
        final ended = await at(DateTime.utc(2026, 12, 1, 22, 1), force: true);
        expect(ended.toOption().toNullable(), const MaintenanceNotice.none());
      },
    );

    test('a window dismissed while the read runs stays hidden, also when it '
        'could not be stored', () async {
      when(() => repo.window(force: any(named: 'force'))).thenAnswer((_) async {
        dismissedKey = _window.key;
        return Right(_window);
      });
      expect(
        (await at(DateTime.utc(2026, 12, 1, 21))).toOption().toNullable(),
        const MaintenanceNotice.none(),
      );
      verifyNever(() => store.read());
    });
  });

  group('ResolveOutageUseCase', () {
    test('is maintenance only while a known window is active', () async {
      final resolve = ResolveOutageUseCase();
      Future<bool?> at(DateTime t, [MaintenanceStatus? shown]) => withClock(
        Clock.fixed(t),
        () async => (await resolve(
          shown ?? const MaintenanceStatus(),
        )).toOption().toNullable()?.blocking,
      );
      final known = MaintenanceStatus(window: _window);

      expect(await at(DateTime.utc(2026, 12, 1, 21)), isFalse);
      expect(await at(DateTime.utc(2026, 12, 1, 21), known), isTrue);
      expect(await at(DateTime.utc(2026, 12, 1, 23), known), isFalse);

      final blocking = MaintenanceStatus(blocking: true, window: _window);
      expect(
        await withClock(
          Clock.fixed(DateTime.utc(2026, 12, 1, 23)),
          () => resolve(blocking),
        ),
        Right<Failure, MaintenanceStatus>(blocking),
      );
    });
  });

  group('DismissMaintenanceBannerUseCase', () {
    late _MockDismissalRepository store;
    late DismissMaintenanceBannerUseCase useCase;

    setUp(() {
      store = _MockDismissalRepository();
      useCase = DismissMaintenanceBannerUseCase(store);
    });

    test('a banner writes the window key and goes', () async {
      when(() => store.write(any())).thenAnswer((_) async => const Right(unit));

      final result = await useCase(MaintenanceNotice.banner(_window));

      expect(
        result,
        Right<Failure, DismissedMaintenance>((
          notice: const MaintenanceNotice.none(),
          key: _window.key,
        )),
      );
      verify(() => store.write(_window.key)).called(1);
    });

    test('a banner goes even when the write fails', () async {
      when(() => store.write(any())).thenAnswer(
        (_) async => const Left(AppUpdateStorageFailure(source: 'store')),
      );

      final result = await useCase(MaintenanceNotice.banner(_window));

      expect(
        result,
        Right<Failure, DismissedMaintenance>((
          notice: const MaintenanceNotice.none(),
          key: _window.key,
        )),
      );
    });

    test('no banner writes nothing', () async {
      final result = await useCase(const MaintenanceNotice.none());

      expect(
        result,
        const Right<Failure, DismissedMaintenance>((
          notice: MaintenanceNotice.none(),
          key: null,
        )),
      );
      verifyNever(() => store.write(any()));
    });
  });
}
