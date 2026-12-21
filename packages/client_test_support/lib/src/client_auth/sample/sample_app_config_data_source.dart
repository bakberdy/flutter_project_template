// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/common/data/models/app_config_model/app_config_model.dart';
import 'package:client_auth/src/common/data/models/app_version_gate_model/app_version_gate_model.dart';
import 'package:client_auth/src/common/data/models/maintenance_window_model/maintenance_window_model.dart';
import 'package:client_auth/src/common/domain/entities/app_version_gate.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:clock/clock.dart';

/// What the sample app configuration reports.
enum SampleAppState {
  /// No update, no maintenance.
  normal,

  /// A newer version exists; a banner offers it.
  optionalUpdate,

  /// The installed version is too old; a full-screen state blocks the app.
  requiredUpdate,

  /// Maintenance starts in one hour; a banner announces it.
  maintenanceSoon,

  /// Maintenance runs now and ends in one hour; a full-screen state blocks
  /// the app.
  maintenanceNow,
}

/// [AppConfigRemoteDataSource] on memory. The state it reports comes from
/// the build define `SAMPLE_APP_STATE` (one of the names of
/// [SampleAppState]; `normal` when absent), for example
/// `--dart-define=SAMPLE_APP_STATE=requiredUpdate`. A test or a developer
/// changes [state] at run time, or sets [config] to answer something else.
class SampleAppConfigDataSource implements AppConfigRemoteDataSource {
  SampleAppConfigDataSource() : state = _fromDefine();

  /// The operation of [getConfig], for [behavior].
  static const getConfigOp = 'app_config.get_config';

  static const _storeUrl = 'https://example.com/app';

  /// Delays, holds and fails the calls.
  final SampleCalls behavior = SampleCalls();

  SampleAppState state;

  /// Answered instead of the one [state] describes, when set.
  AppConfigModel? config;

  static SampleAppState _fromDefine() {
    const name = String.fromEnvironment('SAMPLE_APP_STATE');
    return SampleAppState.values.asNameMap()[name] ?? SampleAppState.normal;
  }

  @override
  Future<AppConfigModel> getConfig({bool force = false}) async {
    await behavior.enter(getConfigOp);
    final fixed = config;
    if (fixed != null) return fixed;
    final now = clock.now();
    return switch (state) {
      SampleAppState.normal => const AppConfigModel(),
      SampleAppState.optionalUpdate => const AppConfigModel(
        versionGate: AppVersionGateModel(
          kind: AppUpdateKind.optional,
          latestVersion: '99.0.0',
          storeUrl: _storeUrl,
        ),
      ),
      SampleAppState.requiredUpdate => const AppConfigModel(
        versionGate: AppVersionGateModel(
          kind: AppUpdateKind.mandatory,
          latestVersion: '99.0.0',
          storeUrl: _storeUrl,
        ),
      ),
      SampleAppState.maintenanceSoon => AppConfigModel(
        maintenance: MaintenanceWindowModel(
          startsAt: now.add(const Duration(hours: 1)),
          endsAt: now.add(const Duration(hours: 3)),
        ),
      ),
      SampleAppState.maintenanceNow => AppConfigModel(
        maintenance: MaintenanceWindowModel(
          startsAt: now.subtract(const Duration(minutes: 5)),
          endsAt: now.add(const Duration(hours: 1)),
        ),
      ),
    };
  }
}
