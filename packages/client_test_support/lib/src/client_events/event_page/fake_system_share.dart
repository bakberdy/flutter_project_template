// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/common/invitations/domain/repositories/system_share.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// What was handed to the OS share sheet.
typedef FakeSharedText = ({String text, String? subject});

/// The OS share sheet (BRQ-07 S1, R1): it opens nothing, it remembers what it
/// was given. The app sends nothing itself.
///
/// The plugin (`share_plus`) is not mocked; the module's own service contract
/// is replaced.
class FakeSystemShare implements SystemShare {
  /// What the sheet was opened with, oldest first.
  final List<FakeSharedText> shared = [];

  @override
  FutureEither<Unit> share({required String text, String? subject}) async {
    shared.add((text: text, subject: subject));
    return const Right(unit);
  }
}
