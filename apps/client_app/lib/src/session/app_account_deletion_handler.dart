import 'dart:async';

import 'package:shared/shared.dart';

/// Reacts to a deletion request the user just made (BRQ-01 A19): the tokens
/// go, the deletion flow closes and the deletion-pending state shows.
class AppAccountDeletionHandler implements AccountDeletionHandler {
  AppAccountDeletionHandler({
    required this.clearTokens,
    required this.closeFlow,
    required this.report,
  });

  final Future<void> Function() clearTokens;
  final void Function() closeFlow;
  final void Function(DateTime dueOn) report;

  @override
  Future<void> onDeletionRequested(DateTime dueOn) async {
    await clearTokens();
    closeFlow();
    report(dueOn);
  }
}
