// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/data_export/domain/failures/export_link_not_opened_failure.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The system browser the export link opens in: `url_launcher` is a plugin
/// and cannot run in a widget test, so the module's `DataExportLauncher`
/// contract is faked. Remembers what it was asked to open; [canOpen] false
/// plays a link the system cannot open.
class FakeDataExportLauncher implements DataExportLauncher {
  static const openOp = 'data_export.open_link';

  /// The links opened, oldest first.
  final List<Uri> opened = [];

  /// Whether the system opens the link.
  bool canOpen = true;

  @override
  FutureEither<Unit> open(Uri uri) async {
    await FakeCallControl.instance.enter(openOp);
    if (!canOpen) {
      return Left(ExportLinkNotOpenedFailure(source: '$runtimeType.open'));
    }
    opened.add(uri);
    return const Right(unit);
  }
}
