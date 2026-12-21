// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/profile_photos/domain/repositories/app_settings_repository.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The `AppSettingsRepository` service contract in place of the `app_settings`
/// plugin: it only counts the times "Open settings" was used.
class FakeAppSettingsRepository implements AppSettingsRepository {
  /// The operation a test holds or counts with `FakeCallControl`.
  static const openOp = 'app_settings.open';

  /// How many times the system settings were opened.
  int opened = 0;

  @override
  FutureEither<Unit> open() async {
    await FakeCallControl.instance.enter(openOp);
    opened += 1;
    return const Right(unit);
  }
}
