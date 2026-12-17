import 'dart:async';

import 'package:client_auth/src/features/risk_acknowledgment/domain/analytics/risk_acknowledgment_events.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/acknowledgment_document.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/repositories/risk_acknowledgment_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class AcceptRiskAcknowledgmentParams extends Equatable {
  const AcceptRiskAcknowledgmentParams({
    required this.kind,
    required this.documents,
  });

  final AcknowledgmentKind kind;

  /// The versions shown on the screen; the server refuses an outdated set
  /// with `DOCUMENT_VERSION_NOT_CURRENT`.
  final List<AcknowledgmentDocument> documents;

  @override
  List<Object?> get props => [kind, documents];
}

/// Stores the acceptance with the time and the document versions (BRQ-01 S6
/// step 3, A21). The server keeps the time; a failure is tracked once.
@lazySingleton
class AcceptRiskAcknowledgmentUseCase
    extends UseCase<Unit, AcceptRiskAcknowledgmentParams> {
  AcceptRiskAcknowledgmentUseCase(this._repository);

  final RiskAcknowledgmentRepository _repository;

  @override
  FutureEither<Unit> call(AcceptRiskAcknowledgmentParams params) async {
    final result = await _repository.accept(params.kind, params.documents);
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          RiskAcknowledgmentUseCaseEvent.failure('accept', failure),
        ),
      ),
      (_) {},
    );
    return result;
  }
}
