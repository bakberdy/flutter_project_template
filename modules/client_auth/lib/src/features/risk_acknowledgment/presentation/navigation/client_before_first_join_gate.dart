import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/before_first_join_outcome.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/ensure_before_first_join_use_case.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// [BeforeFirstJoinGate] of the client app (Story 104.1): the phone check and
/// the risk acknowledgment, as one use case.
class ClientBeforeFirstJoinGate implements BeforeFirstJoinGate {
  ClientBeforeFirstJoinGate(this._ensure);

  final EnsureBeforeFirstJoinUseCase _ensure;

  @override
  FutureEither<bool> ensure(AcknowledgmentKind kind) async {
    final result = await _ensure(kind);
    return result.map((outcome) => outcome == BeforeFirstJoinOutcome.cleared);
  }
}
