import 'dart:async';

import 'package:client_auth/src/features/risk_acknowledgment/domain/services/risk_acknowledgment_prompt.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/shared.dart';

/// [RiskAcknowledgmentPrompt] of the client app (Story 104.1): opens
/// the risk acknowledgment by path (`ClientAuthPaths.riskAcknowledgment`) on
/// the root router and completes with the person's answer. Calls made while
/// the screen is open share its answer. A failing push completes with a
/// failure and leaves the prompt usable.
class ClientRiskAcknowledgmentPrompt implements RiskAcknowledgmentPrompt {
  ClientRiskAcknowledgmentPrompt({required this._openPath});

  /// Pushes a path and completes with the screen's result
  /// (null when it was closed).
  final Future<bool?> Function(String path) _openPath;
  final Map<AcknowledgmentKind, Completer<Either<Failure, bool>>> _pending = {};

  @override
  FutureEither<bool> show(AcknowledgmentKind kind) {
    final pending = _pending[kind];
    if (pending != null) return pending.future;
    final completer = _pending[kind] = Completer<Either<Failure, bool>>();
    void complete(Either<Failure, bool> answer) {
      if (_pending[kind] == completer) _pending.remove(kind);
      if (!completer.isCompleted) completer.complete(answer);
    }

    unawaited(_open(kind, complete));
    return completer.future;
  }

  Future<void> _open(
    AcknowledgmentKind kind,
    void Function(Either<Failure, bool> answer) complete,
  ) async {
    try {
      final accepted = await _openPath(
        ClientAuthPaths.riskAcknowledgmentFor(kind.name),
      );
      // A dismissed screen counts as declined.
      complete(Right(accepted ?? false));
    } on Object {
      // The push failed: the prompt stays usable.
      complete(Left(UnknownFailure(source: '$runtimeType.show')));
    }
  }
}
