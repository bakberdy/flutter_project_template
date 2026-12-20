// The store contract, the export status and the sample live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/domain/data_export_id_store.dart';
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/data_export/data/datasources/sample_data_export_remote_data_source.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_test_support/src/testing/client_test_router.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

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

/// The sample data source of the data export, for a test to change how long
/// it prepares or keeps the file.
SampleDataExportRemoteDataSource get sampleDataExport =>
    sl<DataExportRemoteDataSource>() as SampleDataExportRemoteDataSource;

/// Puts an export of the sample account in [status] AND in the store of this
/// device (the screen reads the export id it kept after the last request).
/// Without the id the screen shows "no export yet", as on a second device.
///
/// The state of a sample export follows the time since the request, so the
/// request is put that far in the past; [requestedAgo] overrides it.
Future<void> seedDataExport(
  DataExportStatus status, {
  Duration? requestedAgo,
}) async {
  final export = sampleDataExport;
  final ago =
      requestedAgo ??
      switch (status) {
        DataExportStatus.preparing => Duration.zero,
        DataExportStatus.ready =>
          export.prepareFor + const Duration(seconds: 1),
        DataExportStatus.expired =>
          export.prepareFor + export.availableFor + const Duration(seconds: 1),
      };
  const id = 'export-seeded';
  sl<SampleAccountState>().exportRequest = SampleExportRequest(
    id: id,
    requestedAt: clock.now().subtract(ago),
  );
  await sl<DataExportIdStore>().write(id);
}
