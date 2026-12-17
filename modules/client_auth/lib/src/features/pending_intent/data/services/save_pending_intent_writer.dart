import 'dart:async';

import 'package:client_auth/src/features/pending_intent/domain/usecases/save_pending_intent_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Writes a guest's pending intent before the sign-in flow opens.
///
/// A save that takes longer than [timeout] or fails does not hold the flow
/// back (the failure goes to the log); a second write while one runs is
/// ignored (BRQ-01 R4, S2; Story 101.7, D3).
@LazySingleton(as: PendingIntentWriter)
class SavePendingIntentWriter implements PendingIntentWriter {
  SavePendingIntentWriter(this._save, this._talker);

  /// How long a save may take before the flow goes on without it.
  static const timeout = Duration(seconds: 2);

  final SavePendingIntentUseCase _save;
  final Talker _talker;

  bool _saving = false;

  @override
  Future<void> write(PendingIntent intent) async {
    if (_saving) return;
    _saving = true;
    try {
      final result = await _save(intent).timeout(timeout);
      result.fold(
        (failure) => _talker.error('Pending intent not saved: $failure'),
        (_) {},
      );
    } on Object catch (error, stackTrace) {
      _talker.error('Pending intent save failed', error, stackTrace);
    } finally {
      _saving = false;
    }
  }
}
