import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/before_first_join_outcome.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/risk_acknowledgment_state.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/services/risk_acknowledgment_prompt.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/get_risk_acknowledgment_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/shared.dart';

/// The "before first join" gate (BRQ-01 R6, S6, A21, A22, AC15), one use case
/// the join flow (Epic 104) and the publish flow (Epic 105) share:
///
/// 1. the phone of the account is verified (Story 101.4); a person who
///    backs out declines the gate;
/// 2. the risk acknowledgment is current (a current one shows nothing);
///    otherwise the acknowledgment is shown, and a person who declines it
///    declines the gate.
///
/// Built by the client app, which owns the [PhoneVerificationGate].
class EnsureBeforeFirstJoinUseCase
    extends UseCase<BeforeFirstJoinOutcome, AcknowledgmentKind> {
  EnsureBeforeFirstJoinUseCase({
    required this.phoneGate,
    required this.getState,
    required this.prompt,
  });

  final PhoneVerificationGate phoneGate;
  final GetRiskAcknowledgmentUseCase getState;
  final RiskAcknowledgmentPrompt prompt;

  @override
  FutureEither<BeforeFirstJoinOutcome> call(AcknowledgmentKind params) async {
    final verified = await phoneGate.ensureVerified();
    if (!verified) return const Right(BeforeFirstJoinOutcome.declined);
    final result = await getState(params);
    final state = result.fold<RiskAcknowledgmentState?>((_) => null, (s) => s);
    if (state == null) {
      return Left(
        result.fold(
          (failure) => failure,
          (_) => UnknownFailure(source: '$runtimeType'),
        ),
      );
    }
    if (state.isCurrent) return const Right(BeforeFirstJoinOutcome.cleared);
    // A screen that could not be opened counts as declined.
    final accepted = (await prompt.show(params)).getOrElse(() => false);
    return Right(
      accepted
          ? BeforeFirstJoinOutcome.cleared
          : BeforeFirstJoinOutcome.declined,
    );
  }
}
