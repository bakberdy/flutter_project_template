import 'dart:async';

import 'package:client_auth/src/features/risk_acknowledgment/domain/analytics/risk_acknowledgment_events.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/risk_acknowledgment_state.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/repositories/risk_acknowledgment_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Reads whether the person's risk acknowledgment is current and which
/// documents it links to (BRQ-01 S6, AC15). A failure is tracked once.
@lazySingleton
class GetRiskAcknowledgmentUseCase
    extends UseCase<RiskAcknowledgmentState, AcknowledgmentKind> {
  GetRiskAcknowledgmentUseCase(this._repository);

  final RiskAcknowledgmentRepository _repository;

  @override
  FutureEither<RiskAcknowledgmentState> call(AcknowledgmentKind params) async {
    final result = await _repository.getState(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          RiskAcknowledgmentUseCaseEvent.failure('get', failure),
        ),
      ),
      (_) {},
    );
    return result;
  }
}
