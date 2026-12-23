// The states of the app-update and maintenance notices this module owns
// on the
// real blocs, use cases, repositories and local data sources; only the app
// config data source and the store opener are not real. The banner and the
// full-screen overlays that render these states are hosted and tested in
// `apps/client_app`.
import 'package:client_auth/src/common/data/models/app_config_model/app_config_model.dart';
import 'package:client_auth/src/common/data/models/app_version_gate_model/app_version_gate_model.dart';
import 'package:client_auth/src/common/data/models/maintenance_window_model/maintenance_window_model.dart';
import 'package:client_auth/src/common/domain/entities/app_version_gate.dart';
import 'package:client_auth/src/common/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/presentation/blocs/app_update/app_update_bloc.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/maintenance/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

/// The version gate the data source answers for [update] (`none`,
/// `optional`, `mandatory`).
AppVersionGateModel _gate(
  String update, {
  String latest = '1.4.0',
  String? storeUrl = 'https://apps.example/app',
}) => AppVersionGateModel(
  latestVersion: latest,
  kind: switch (update) {
    'optional' => AppUpdateKind.optional,
    'mandatory' => AppUpdateKind.mandatory,
    _ => AppUpdateKind.none,
  },
  storeUrl: storeUrl,
);

final DateTime _now = DateTime.utc(2026, 12, 10, 12);

MaintenanceWindowModel _window({
  required Duration startsIn,
  Duration lasts = const Duration(hours: 2),
}) => MaintenanceWindowModel(
  startsAt: _now.add(startsIn),
  endsAt: _now.add(startsIn).add(lasts),
);

/// The clock the scenario runs on; a test moves it to let time pass.
DateTime _clockNow = _now;

/// A test whose blocs, use cases and timers all read [_clockNow] (the
/// blocs run in the zone they were created in, so they are created in it).
void scenario(String description, Future<void> Function() body) => test(
  description,
  () => withClock(Clock(() => _clockNow), () async {
    _clockNow = _now;
    await body();
  }),
);

void main() {
  late ClientFakeEnvironment env;

  SampleAppConfigDataSource config() => sl<SampleAppConfigDataSource>();

  Future<void> settle() => pumpEventQueue(times: 50);

  Future<AppUpdateBloc> updateBloc({AppVersionGateModel? gate}) async {
    env = await ClientFakeEnvironment.create();
    config().config = AppConfigModel(versionGate: gate);
    final bloc = sl<AppUpdateBloc>();
    addTearDown(bloc.close);
    return bloc;
  }

  Future<MaintenanceBloc> maintenanceBloc({
    MaintenanceWindowModel? window,
    AppVersionGateModel? gate,
  }) async {
    env = await ClientFakeEnvironment.create();
    config().config = AppConfigModel(
      versionGate: gate,
      maintenance: window,
    );
    final bloc = sl<MaintenanceBloc>();
    addTearDown(bloc.close);
    return bloc;
  }

  group('the app update notice', () {
    scenario('up to date, or no version gate: nothing is shown', () async {
      for (final gate in [_gate('none'), null]) {
        final bloc = await updateBloc(gate: gate)
          ..add(const AppUpdateEvent.started());
        await settle();
        expect(bloc.state.update, const AppUpdate.none());
      }
    });

    test(
      'below the latest but supported: the dismissible banner',
      () async {
        final bloc = await updateBloc(gate: _gate('optional'))
          ..add(const AppUpdateEvent.started());
        await settle();
        expect(
          bloc.state.update,
          const AppUpdate.optional(
            latestVersion: '1.4.0',
            storeUrl: 'https://apps.example/app',
          ),
        );
      },
    );

    scenario('below the minimum: the blocking state with the store link '
        '', () async {
      final bloc = await updateBloc(gate: _gate('mandatory'))
        ..add(const AppUpdateEvent.started());
      await settle();
      expect(
        bloc.state.update,
        const AppUpdate.mandatory(storeUrl: 'https://apps.example/app'),
      );
    });

    scenario(
      'a failed check shows nothing and breaks nothing',
      () async {
        final bloc = await updateBloc(gate: _gate('mandatory'));
        sl<SampleAppConfigDataSource>().behavior.failNextOffline(
          SampleAppConfigDataSource.getConfigOp,
        );
        bloc.add(const AppUpdateEvent.started());
        await settle();
        expect(bloc.state.update, const AppUpdate.none());
        // The next check works (after the minute a failure is not retried).
        _clockNow = _now.add(const Duration(minutes: 2));
        bloc.add(const AppUpdateEvent.resumed());
        await settle();
        expect(bloc.state.update, isA<AppUpdateMandatory>());
      },
    );

    scenario('dismissing the banner hides it for that version; a newer version '
        'shows it again', () async {
      final bloc = await updateBloc(gate: _gate('optional'))
        ..add(const AppUpdateEvent.started());
      await settle();
      bloc.add(const AppUpdateEvent.dismissed());
      await settle();
      expect(bloc.state.update, const AppUpdate.none());
      // The same version after a restart (a new bloc, the same device).
      final restarted = sl<AppUpdateBloc>()
        ..add(const AppUpdateEvent.started());
      addTearDown(restarted.close);
      await settle();
      expect(restarted.state.update, const AppUpdate.none());
      // A newer version, after the 5 minutes an answer is reused.
      _clockNow = _now.add(const Duration(minutes: 6));
      config().config = AppConfigModel(
        versionGate: _gate('optional', latest: '1.5.0'),
      );
      final next = sl<AppUpdateBloc>()..add(const AppUpdateEvent.started());
      addTearDown(next.close);
      await settle();
      expect(next.state.update, isA<AppUpdateOptional>());
    });

    scenario('a mandatory update cannot be dismissed', () async {
      final bloc = await updateBloc(gate: _gate('mandatory'))
        ..add(const AppUpdateEvent.started());
      await settle();
      bloc.add(const AppUpdateEvent.dismissed());
      await settle();
      expect(bloc.state.update, isA<AppUpdateMandatory>());
    });

    scenario('Update opens the store page once and keeps the state', () async {
      final bloc = await updateBloc(gate: _gate('mandatory'))
        ..add(const AppUpdateEvent.started());
      await settle();
      bloc.add(const AppUpdateEvent.openStoreRequested());
      await settle();
      expect(sl<FakeAppStoreRepository>().opened, [
        Uri.parse('https://apps.example/app'),
      ]);
      expect(bloc.state.storeFailed, isFalse);
      expect(bloc.state.update, isA<AppUpdateMandatory>());
    });

    scenario('a second tap while the store opens sends nothing more', () async {
      final bloc = await updateBloc(gate: _gate('mandatory'))
        ..add(const AppUpdateEvent.started());
      await settle();
      FakeCallControl.instance.hold(FakeAppStoreRepository.openOp);
      bloc
        ..add(const AppUpdateEvent.openStoreRequested())
        ..add(const AppUpdateEvent.openStoreRequested());
      await settle();
      expect(FakeCallControl.instance.calls(FakeAppStoreRepository.openOp), 1);
      FakeCallControl.instance.release(FakeAppStoreRepository.openOp);
      await settle();
    });

    scenario('the store cannot be reached: the state stays and offers "Try '
        'again"', () async {
      final bloc = await updateBloc(gate: _gate('mandatory'))
        ..add(const AppUpdateEvent.started());
      await settle();
      sl<FakeAppStoreRepository>().reachable = false;
      bloc.add(const AppUpdateEvent.openStoreRequested());
      await settle();
      expect(bloc.state.storeFailed, isTrue);
      expect(bloc.state.update, isA<AppUpdateMandatory>());
      // Trying again once the store is reachable.
      sl<FakeAppStoreRepository>().reachable = true;
      bloc.add(const AppUpdateEvent.openStoreRequested());
      await settle();
      expect(bloc.state.storeFailed, isFalse);
    });

    scenario('a server without a store link: Update fails and reads "Try '
        'again"', () async {
      final bloc = await updateBloc(gate: _gate('mandatory', storeUrl: null))
        ..add(const AppUpdateEvent.started());
      await settle();
      bloc.add(const AppUpdateEvent.openStoreRequested());
      await settle();
      expect(bloc.state.storeFailed, isTrue);
      expect(sl<FakeAppStoreRepository>().opened, isEmpty);
    });

    scenario('nothing to open when there is no update', () async {
      final bloc = await updateBloc(gate: _gate('none'))
        ..add(const AppUpdateEvent.started());
      await settle();
      bloc.add(const AppUpdateEvent.openStoreRequested());
      await settle();
      expect(FakeCallControl.instance.calls(FakeAppStoreRepository.openOp), 0);
    });

    scenario('the update is mandatory once the store fixes nothing and the '
        'server says it is no longer needed: back to normal', () async {
      final bloc = await updateBloc(gate: _gate('mandatory'))
        ..add(const AppUpdateEvent.started());
      await settle();
      config().config = AppConfigModel(versionGate: _gate('none'));
      _clockNow = _now.add(const Duration(minutes: 6));
      bloc.add(const AppUpdateEvent.resumed());
      await settle();
      expect(bloc.state.update, const AppUpdate.none());
    });
  });

  group('the planned maintenance notice', () {
    Future<MaintenanceBloc> started({
      required Duration startsIn,
      Duration lasts = const Duration(hours: 2),
    }) async {
      final bloc = await maintenanceBloc(
        window: _window(startsIn: startsIn, lasts: lasts),
      );
      bloc.add(const MaintenanceEvent.started());
      await settle();
      return bloc;
    }

    MaintenanceWindow expectedWindow(Duration startsIn) =>
        MaintenanceWindowModel(
          startsAt: _now.add(startsIn),
          endsAt: _now.add(startsIn).add(const Duration(hours: 2)),
        );

    scenario('no window: nothing is shown', () async {
      final bloc = await maintenanceBloc();
      bloc.add(const MaintenanceEvent.started());
      await settle();
      expect(bloc.state.notice, const MaintenanceNotice.none());
      expect(bloc.state.blocking, isFalse);
    });

    scenario('30 hours before: nothing yet', () async {
      final bloc = await started(startsIn: const Duration(hours: 30));
      expect(bloc.state.notice, const MaintenanceNotice.none());
    });

    scenario(
      '23 hours before: the banner, the app stays usable',
      () async {
        final bloc = await started(startsIn: const Duration(hours: 23));
        expect(
          bloc.state.notice,
          MaintenanceNotice.banner(expectedWindow(const Duration(hours: 23))),
        );
        expect(bloc.state.blocking, isFalse);
      },
    );

    scenario('during the window with the service up: the banner', () async {
      final bloc = await started(
        startsIn: const Duration(minutes: -30),
      );
      expect(bloc.state.notice, isA<MaintenanceNoticeBanner>());
      expect(bloc.state.blocking, isFalse);
    });

    scenario('a window that has ended: nothing', () async {
      final bloc = await started(
        startsIn: const Duration(hours: -5),
      );
      expect(bloc.state.notice, const MaintenanceNotice.none());
    });

    scenario('dismissing hides the banner for this window; another window '
        'shows again', () async {
      final bloc = await started(startsIn: const Duration(hours: 10));
      bloc.add(const MaintenanceEvent.dismissed());
      await settle();
      expect(bloc.state.notice, const MaintenanceNotice.none());
      final again = sl<MaintenanceBloc>()
        ..add(const MaintenanceEvent.started());
      addTearDown(again.close);
      await settle();
      expect(again.state.notice, const MaintenanceNotice.none());
      config().config = AppConfigModel(
        maintenance: _window(startsIn: const Duration(hours: 12)),
      );
      final other = sl<MaintenanceBloc>()
        ..add(const MaintenanceEvent.started());
      addTearDown(other.close);
      await settle();
      expect(other.state.notice, isA<MaintenanceNoticeBanner>());
    });

    scenario('503 during the window: the blocking state with the end of the '
        'window', () async {
      final bloc = await started(
        startsIn: const Duration(minutes: -30),
      );
      bloc.add(const MaintenanceEvent.serviceUnavailable());
      await settle();
      expect(bloc.state.blocking, isTrue);
      expect(bloc.state.window?.endsAt, _now.add(const Duration(minutes: 90)));
    });

    scenario(
      '503 with no window known: ignored, no maintenance state',
      () async {
        final bloc = await maintenanceBloc();
        bloc.add(const MaintenanceEvent.serviceUnavailable());
        await settle();
        expect(bloc.state.blocking, isFalse);
      },
    );

    scenario('503 before the window starts is not maintenance', () async {
      final bloc = await started(startsIn: const Duration(hours: 5));
      bloc.add(const MaintenanceEvent.serviceUnavailable());
      await settle();
      expect(bloc.state.blocking, isFalse);
    });

    Future<MaintenanceBloc> blocked() async {
      final bloc = await started(
        startsIn: const Duration(minutes: -30),
      );
      bloc.add(const MaintenanceEvent.serviceUnavailable());
      await settle();
      expect(bloc.state.blocking, isTrue);
      return bloc;
    }

    scenario('Try again with the service still down inside the window: the '
        'state stays', () async {
      final bloc = await blocked();
      sl<SampleAppConfigDataSource>().behavior.failNext(
        SampleAppConfigDataSource.getConfigOp,
        statusCode: 503,
        errorCode: 'SERVICE_UNAVAILABLE',
      );
      bloc.add(const MaintenanceEvent.retryRequested());
      await settle();
      expect(bloc.state.blocking, isTrue);
      expect(bloc.state.retryButton, ButtonStatus.enabled);
    });

    scenario(
      'Try again once the service is up: the state is removed',
      () async {
        final bloc = await blocked();
        bloc.add(const MaintenanceEvent.retryRequested());
        await settle();
        expect(bloc.state.blocking, isFalse);
      },
    );

    scenario(
      'Try again loads once: a second tap while it runs is dropped',
      () async {
        final bloc = await blocked();
        final before = sl<SampleAppConfigDataSource>().behavior.calls(
          SampleAppConfigDataSource.getConfigOp,
        );
        sl<SampleAppConfigDataSource>().behavior.hold(
          SampleAppConfigDataSource.getConfigOp,
        );
        bloc
          ..add(const MaintenanceEvent.retryRequested())
          ..add(const MaintenanceEvent.retryRequested());
        await settle();
        expect(bloc.state.retryButton, ButtonStatus.loading);
        expect(
          sl<SampleAppConfigDataSource>().behavior.calls(
            SampleAppConfigDataSource.getConfigOp,
          ),
          before + 1,
        );
        sl<SampleAppConfigDataSource>().behavior.release(
          SampleAppConfigDataSource.getConfigOp,
        );
        await settle();
        expect(bloc.state.retryButton, ButtonStatus.enabled);
      },
    );

    scenario('Try again after the window has ended: the state is removed even '
        'when the read fails', () async {
      final bloc = await blocked();
      sl<SampleAppConfigDataSource>().behavior.failNextOffline(
        SampleAppConfigDataSource.getConfigOp,
      );
      _clockNow = _now.add(const Duration(hours: 3));
      bloc.add(const MaintenanceEvent.retryRequested());
      await settle();
      // The window is over: it has nothing left to block.
      expect(bloc.state.blocking, isFalse);
    });

    scenario('a check that fails keeps the window known so far', () async {
      final bloc = await started(startsIn: const Duration(hours: 10));
      final shown = bloc.state.notice;
      sl<SampleAppConfigDataSource>().behavior.failNextOffline(
        SampleAppConfigDataSource.getConfigOp,
      );
      bloc.add(const MaintenanceEvent.resumed());
      await settle();
      expect(bloc.state.notice, shown);
    });
  });

  tearDown(() => env.dispose());
}
