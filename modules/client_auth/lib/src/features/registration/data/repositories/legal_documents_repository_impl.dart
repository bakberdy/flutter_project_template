import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LegalDocumentsRepository)
class LegalDocumentsRepositoryImpl implements LegalDocumentsRepository {
  LegalDocumentsRepositoryImpl(this._remote);

  final LegalDocumentsRemoteDataSource _remote;

  @override
  FutureEither<List<ConsentDocument>> currentConsents({
    required String languageCode,
  }) async {
    try {
      final consents = await _remote.listConsents(languageCode: languageCode);
      return Right(consents);
    } on Exception catch (error) {
      return Left(
        await error.toFailure(source: '$runtimeType.currentConsents'),
      );
    }
  }
}
