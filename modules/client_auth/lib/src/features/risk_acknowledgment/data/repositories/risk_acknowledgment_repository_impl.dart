import 'package:client_auth/src/features/risk_acknowledgment/data/api/risk_acknowledgment_api.dart'
    as api;
import 'package:client_auth/src/features/risk_acknowledgment/data/datasources/risk_acknowledgment_remote_data_source.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/acknowledgment_document.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/risk_acknowledgment_state.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/repositories/risk_acknowledgment_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Singleton(as: RiskAcknowledgmentRepository)
class RiskAcknowledgmentRepositoryImpl implements RiskAcknowledgmentRepository {
  RiskAcknowledgmentRepositoryImpl(this._remote);

  final RiskAcknowledgmentRemoteDataSource _remote;

  @override
  FutureEither<RiskAcknowledgmentState> getState(
    AcknowledgmentKind kind,
  ) async {
    try {
      final account = await _remote.getCurrentUser();
      final acknowledgments = account.riskAcknowledgments;
      final state = switch (kind) {
        AcknowledgmentKind.participant => acknowledgments.participant,
        AcknowledgmentKind.organizer => acknowledgments.organizer,
      };
      return Right(
        RiskAcknowledgmentState(
          isCurrent: state.isCurrent,
          documents: [
            for (final document in state.requiredDocuments)
              AcknowledgmentDocument(
                type: document.documentType,
                version: document.version,
              ),
          ],
        ),
      );
    } on Object catch (error) {
      return Left(await _failure(error, 'getState'));
    }
  }

  @override
  FutureEither<Unit> accept(
    AcknowledgmentKind kind,
    List<AcknowledgmentDocument> documents,
  ) async {
    try {
      await _remote.accept(
        api.UserAcknowledgmentRequest(
          type: switch (kind) {
            AcknowledgmentKind.participant =>
              api.UserAcknowledgmentType.participant,
            AcknowledgmentKind.organizer =>
              api.UserAcknowledgmentType.organizer,
          },
          accepted: true,
          documents: [
            for (final document in documents)
              api.UserDocumentVersion(
                documentType: document.type,
                version: document.version,
              ),
          ],
        ),
      );
      return const Right(unit);
    } on Object catch (error) {
      return Left(await _failure(error, 'accept'));
    }
  }

  Future<Failure> _failure(Object error, String operation) async {
    if (error is Exception) {
      return error.toFailure(source: '$runtimeType.$operation');
    }
    // A response that does not match the contract (generated decoders throw
    // errors, not exceptions).
    return InvalidResponseFailure(source: '$runtimeType.$operation');
  }
}
