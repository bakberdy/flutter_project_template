import 'package:client_auth/src/common/domain/entities/app_version_gate.dart';
import 'package:client_auth/src/common/domain/failures/app_update_storage_failure.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update_check.dart';
import 'package:client_auth/src/features/app_update/domain/failures/app_store_unavailable_failure.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_config_repository.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_store_repository.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_repository.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/dismiss_app_update_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/load_app_update_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/open_store_use_case.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockConfig extends Mock implements AppConfigRepository {}

class _MockDismissal extends Mock implements AppUpdateDismissalRepository {}

class _MockStore extends Mock implements AppStoreRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

const _storeUrl = 'https://apps.apple.com/app/example/id1';

AppVersionGate _gate(AppUpdateKind kind, {String latest = '1.4.0'}) =>
    AppVersionGate(kind: kind, latestVersion: latest, storeUrl: _storeUrl);

void main() {
  late _MockAnalyticsProvider analytics;

  setUpAll(() {
    registerFallbackValue(Uri());
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    sl.registerSingleton(Analytics([analytics]));
  });

  tearDown(() => sl.unregister<Analytics>());

  group('LoadAppUpdateUseCase', () {
    late _MockConfig config;
    late _MockDismissal dismissal;
    late LoadAppUpdateUseCase useCase;
    // What the Bloc keeps between two checks.
    late AppUpdateCheck check;
    late String? dismissedVersion;
    final start = DateTime.utc(2026, 11, 28, 10);

    setUp(() {
      config = _MockConfig();
      dismissal = _MockDismissal();
      when(() => dismissal.read()).thenAnswer((_) async => const Right(null));
      useCase = LoadAppUpdateUseCase(config, dismissal);
      check = const AppUpdateCheck();
      dismissedVersion = null;
    });

    void answer(AppVersionGate? gate) =>
        when(() => config.versionGate()).thenAnswer((_) async => Right(gate));

    /// The notice to show; null when the server gave no answer.
    Future<AppUpdate?> at(DateTime time) async {
      final result = await withClock(
        Clock.fixed(time),
        () => useCase((check: check, dismissedVersion: dismissedVersion)),
      );
      final answer = result.getOrElse(() => fail('the use case failed'));
      check = answer.check;
      return answer.update;
    }

    test('up to date shows nothing', () async {
      answer(_gate(AppUpdateKind.none));

      expect(
        await at(start),
        const AppUpdate.none(),
      );
    });

    test('no version gate shows nothing', () async {
      answer(null);

      expect(
        await at(start),
        const AppUpdate.none(),
      );
    });

    test('an optional update carries the latest version', () async {
      answer(_gate(AppUpdateKind.optional));

      expect(
        await at(start),
        const AppUpdate.optional(latestVersion: '1.4.0', storeUrl: _storeUrl),
      );
    });

    test('a mandatory update carries the store URL', () async {
      answer(_gate(AppUpdateKind.mandatory));

      expect(
        await at(start),
        const AppUpdate.mandatory(storeUrl: _storeUrl),
      );
    });

    test('a dismissed version stays hidden, a newer one shows', () async {
      when(
        () => dismissal.read(),
      ).thenAnswer((_) async => const Right('1.4.0'));
      answer(_gate(AppUpdateKind.optional));
      expect(
        await at(start),
        const AppUpdate.none(),
      );

      // The cached gate is re-judged against the dismissal.
      when(
        () => dismissal.read(),
      ).thenAnswer((_) async => const Right('1.3.0'));
      expect(
        await at(start),
        const AppUpdate.optional(latestVersion: '1.4.0', storeUrl: _storeUrl),
      );
    });

    test('a new latest version shows after an older dismissal', () async {
      when(
        () => dismissal.read(),
      ).thenAnswer((_) async => const Right('1.4.0'));
      answer(_gate(AppUpdateKind.optional, latest: '1.5.0'));

      expect(
        await at(start),
        const AppUpdate.optional(latestVersion: '1.5.0', storeUrl: _storeUrl),
      );
    });

    test('a dismissal never hides a mandatory update', () async {
      when(
        () => dismissal.read(),
      ).thenAnswer((_) async => const Right('1.4.0'));
      answer(_gate(AppUpdateKind.mandatory));

      expect(
        await at(start),
        const AppUpdate.mandatory(storeUrl: _storeUrl),
      );
    });

    test('an unreadable dismissal shows the banner', () async {
      when(() => dismissal.read()).thenAnswer(
        (_) async => const Left(AppUpdateStorageFailure(source: 'store')),
      );
      answer(_gate(AppUpdateKind.optional));

      expect(await at(start), isA<AppUpdateOptional>());
      expect(await at(start), isA<AppUpdateOptional>());
    });

    test('reuses the answer within 5 minutes and reads again after', () async {
      answer(_gate(AppUpdateKind.optional));

      await at(start);
      await at(start.add(const Duration(minutes: 4, seconds: 59)));
      verify(() => config.versionGate()).called(1);

      await at(start.add(const Duration(minutes: 6)));
      verify(() => config.versionGate()).called(1);
    });

    test('a failure is not cached beyond the 1 minute back-off', () async {
      const failure = NoConnectionFailure(source: 'test');
      when(() => config.versionGate())
          .thenAnswer((_) async => const Left(failure));
      expect(await at(start), isNull);

      answer(_gate(AppUpdateKind.none));
      expect(
        await at(start.add(const Duration(minutes: 1, seconds: 1))),
        const AppUpdate.none(),
      );
      verify(() => config.versionGate()).called(2);
    });

    test(
      'a failing endpoint is not called or tracked again within 1 minute',
      () async {
        const failure = NoConnectionFailure(source: 'test');
        when(() => config.versionGate())
            .thenAnswer((_) async => const Left(failure));

        await at(start);
        final again = await at(start.add(const Duration(seconds: 59)));
        await pumpEventQueue();

        expect(again, isNull);
        verify(() => config.versionGate()).called(1);
        verify(() => analytics.track(any())).called(1);
      },
    );

    test('a success after the back-off caches for 5 minutes', () async {
      const failure = NoConnectionFailure(source: 'test');
      when(() => config.versionGate())
          .thenAnswer((_) async => const Left(failure));
      await at(start);

      answer(_gate(AppUpdateKind.none));
      final later = start.add(const Duration(minutes: 2));
      await at(later);
      await at(later.add(const Duration(minutes: 4)));

      verify(() => config.versionGate()).called(2);
    });

    test('a version dismissed in this run stays hidden when it could not '
        'be stored', () async {
      answer(_gate(AppUpdateKind.optional));
      dismissedVersion = '1.4.0';

      expect(await at(start), const AppUpdate.none());
      verifyNever(() => dismissal.read());
    });

    test('a failure keeps the last answer', () async {
      answer(_gate(AppUpdateKind.optional));
      await at(start);
      when(() => config.versionGate()).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      expect(await at(start.add(const Duration(minutes: 6))), isNull);
      expect(check.gate, _gate(AppUpdateKind.optional));
    });
  });

  group('DismissAppUpdateUseCase', () {
    late _MockDismissal store;
    late DismissAppUpdateUseCase useCase;

    setUp(() {
      store = _MockDismissal();
      useCase = DismissAppUpdateUseCase(store);
    });

    const optional = AppUpdate.optional(
      latestVersion: '1.4.0',
      storeUrl: _storeUrl,
    );
    const hidden = Right<Failure, DismissedAppUpdate>((
      update: AppUpdate.none(),
      version: '1.4.0',
    ));

    test('stores the dismissed version and hides the banner', () async {
      when(() => store.write(any())).thenAnswer((_) async => const Right(unit));

      expect(await useCase(optional), hidden);
      verify(() => store.write('1.4.0')).called(1);
    });

    test('a write that fails still hides the banner', () async {
      when(() => store.write(any())).thenAnswer(
        (_) async => const Left(AppUpdateStorageFailure(source: 'store')),
      );

      expect(await useCase(optional), hidden);
    });

    test('a mandatory update or none stays and stores nothing', () async {
      for (final update in const [
        AppUpdate.mandatory(storeUrl: _storeUrl),
        AppUpdate.none(),
      ]) {
        expect(
          await useCase(update),
          Right<Failure, DismissedAppUpdate>((update: update, version: null)),
        );
      }
      verifyNever(() => store.write(any()));
    });
  });

  group('OpenStoreUseCase', () {
    late _MockStore opener;
    late OpenStoreUseCase useCase;
    const unavailable = Left<Failure, Unit>(
      AppStoreUnavailableFailure(source: 'OpenStoreUseCase'),
    );
    const refused = Left<Failure, Unit>(
      AppStoreUnavailableFailure(source: 'opener'),
    );

    setUp(() {
      opener = _MockStore();
      useCase = OpenStoreUseCase(opener);
    });

    test('opens the store page', () async {
      when(
        () => opener.open(any()),
      ).thenAnswer((_) async => const Right(unit));

      expect(
        await useCase(
          const AppUpdate.optional(latestVersion: '2', storeUrl: _storeUrl),
        ),
        const Right<Failure, Unit>(unit),
      );
      verify(() => opener.open(Uri.parse(_storeUrl))).called(1);
    });

    test('with no update there is nothing to open', () async {
      expect(
        await useCase(const AppUpdate.none()),
        const Right<Failure, Unit>(unit),
      );
      verifyNever(() => opener.open(any()));
    });

    test('a launch that fails keeps the failure', () async {
      when(() => opener.open(any())).thenAnswer((_) async => refused);

      expect(
        await useCase(const AppUpdate.mandatory(storeUrl: _storeUrl)),
        refused,
      );
    });

    test('a null, empty or unsafe URL is never launched', () async {
      for (final url in [
        null,
        '',
        'javascript:alert(1)',
        'file:///etc/hosts',
        'http://store.example/app',
        'https:///app',
        'https://',
      ]) {
        expect(
          await useCase(AppUpdate.mandatory(storeUrl: url)),
          unavailable,
          reason: '$url',
        );
      }
      verifyNever(() => opener.open(any()));
    });

    test('a store scheme opens only on its own platform', () async {
      when(
        () => opener.open(any()),
      ).thenAnswer((_) async => const Right(unit));
      const cases = {
        'itms-apps://apps.apple.com/app/id1': TargetPlatform.iOS,
        'market://details?id=example.app': TargetPlatform.android,
      };
      for (final MapEntry(key: url, value: own) in cases.entries) {
        for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          expect(
            await useCase(AppUpdate.mandatory(storeUrl: url)),
            platform == own ? const Right<Failure, Unit>(unit) : unavailable,
            reason: '$url on $platform',
          );
        }
      }
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('analytics', () {
    late _MockConfig config;
    late _MockDismissal dismissal;
    late LoadAppUpdateUseCase useCase;

    setUp(() {
      config = _MockConfig();
      dismissal = _MockDismissal();
      when(() => dismissal.read()).thenAnswer((_) async => const Right(null));
      when(
        () => dismissal.write(any()),
      ).thenAnswer((_) async => const Right(unit));
      useCase = LoadAppUpdateUseCase(config, dismissal);
    });

    test('a failure tracks one event with failure properties only', () async {
      when(() => config.versionGate()).thenAnswer(
        (_) async => const Left<Failure, AppVersionGate?>(
          BackendFailure(
            source: 'test',
            message: 'Not found',
            details: FailureDetails(
              statusCode: 404,
              type: FailureType.alert,
              errorCode: 'NOT_FOUND',
            ),
          ),
        ),
      );

      await useCase((check: const AppUpdateCheck(), dismissedVersion: null));
      await pumpEventQueue();

      final event =
          verify(() => analytics.track(captureAny())).captured.single
              as AnalyticsEvent;
      expect(event.name, 'app_update_load_usecase_failure');
      expect(event.properties, {
        AnalyticsPropertyKeys.failureType: FailureType.alert.name,
        AnalyticsPropertyKeys.errorCode: 'NOT_FOUND',
        AnalyticsPropertyKeys.failureSource: 'test',
      });
    });

    test('none, optional, mandatory and dismissal track nothing', () async {
      for (final kind in AppUpdateKind.values) {
        when(() => config.versionGate())
            .thenAnswer((_) async => Right(_gate(kind)));
        await useCase((check: const AppUpdateCheck(), dismissedVersion: null));
      }
      await DismissAppUpdateUseCase(dismissal)(
        const AppUpdate.optional(latestVersion: '1.4.0', storeUrl: null),
      );
      await OpenStoreUseCase(
        _MockStore(),
      )(const AppUpdate.mandatory(storeUrl: null));
      await pumpEventQueue();

      verifyNever(() => analytics.track(any()));
    });
  });
}
