// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/common/domain/link_not_opened_failure.dart';
import 'package:client_profile/src/common/domain/repositories/external_link_repository.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The `ExternalLinkRepository` service contract in place of the `url_launcher`
/// plugin, which cannot run in a widget test. Remembers what it was asked to
/// open; [canOpen] false plays a link the system cannot open.
class FakeExternalLinkRepository implements ExternalLinkRepository {
  static const openOp = 'external_link.open';

  /// The links opened, oldest first.
  final List<Uri> opened = [];

  /// Whether the system opens the link.
  bool canOpen = true;

  @override
  FutureEither<Unit> open(Uri uri) async {
    await FakeCallControl.instance.enter(openOp);
    if (!canOpen) {
      return Left(LinkNotOpenedFailure(source: '$runtimeType.open'));
    }
    opened.add(uri);
    return const Right(unit);
  }
}
