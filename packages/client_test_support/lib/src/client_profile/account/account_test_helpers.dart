// The store contract and the export status live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/data_export/data/api/exports.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:client_test_support/src/client_profile/account/fake_data_export_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_test_router.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// The generated texts of `client_profile` for [locale]: tests look labels up
/// here instead of writing UI strings.
Future<ClientProfileLocalizations> loadProfileL10n(Locale locale) =>
    ClientProfileLocalizations.delegate.load(locale);

/// What a screen asked the shell to do through the navigation bloc.
extension AccountShellCommands on ClientTestRouter {
  /// Sign-out was requested (`CoreNavigationEvent.loggedOut`).
  bool get signOutRequested => coreNavigation.state.pendingCommands.any(
    (command) => command is LoggedOutNavigationCommand,
  );

  /// A reload of the account state was requested
  /// (`CoreNavigationEvent.refreshUser`).
  bool get userRefreshRequested => coreNavigation.state.pendingCommands.any(
    (command) => command is RefreshUserNavigationCommand,
  );
}

/// Puts an export on the server in [status] AND in the store of this device
/// (the screen reads the export id it kept after the last request). Without
/// the id the screen shows "no export yet", as on a second device.
Future<void> seedDataExport(
  UserDataExportStatus status, {
  Duration requestedAgo = const Duration(hours: 2),
  Duration readyAgo = const Duration(hours: 1),
  Duration? nextRequestIn,
}) async {
  sl<FakeDataExportRemoteDataSource>().seed(
    status,
    requestedAgo: requestedAgo,
    readyAgo: readyAgo,
    nextRequestIn: nextRequestIn,
  );
  await sl<DataExportIdStore>().write(FakeDataExportRemoteDataSource.exportId);
}
