import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/acknowledgment_document.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/risk_acknowledgment_state.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/shared.dart';

/// Reads and stores the risk acknowledgment (`users_get_current_user`,
/// `users_accept_risk_acknowledgment`).
abstract interface class RiskAcknowledgmentRepository {
  FutureEither<RiskAcknowledgmentState> getState(AcknowledgmentKind kind);

  FutureEither<Unit> accept(
    AcknowledgmentKind kind,
    List<AcknowledgmentDocument> documents,
  );
}
