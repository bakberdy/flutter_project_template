// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/app_update/domain/failures/app_store_unavailable_failure.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/store_opener.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Opens the store page, in place of the `url_launcher` plugin (not mocked
/// here): the module's own `StoreOpener` contract is faked (BRQ-01 S9, A24).
class FakeStoreOpener implements StoreOpener {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const openOp = 'store_opener.open';

  /// Whether the store can be reached; false plays A24.
  bool reachable = true;

  /// The store pages opened, oldest first.
  final List<Uri> opened = [];

  @override
  FutureEither<Unit> open(Uri url) async {
    await FakeCallControl.instance.enter(openOp);
    if (!reachable) {
      return Left(AppStoreUnavailableFailure(source: '$runtimeType.open'));
    }
    opened.add(url);
    return const Right(unit);
  }
}
