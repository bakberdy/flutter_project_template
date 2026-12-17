import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart';
import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:client_auth/src/common/domain/repositories/legal_document_text_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: LegalDocumentTextRepository)
class LegalDocumentTextRepositoryImpl implements LegalDocumentTextRepository {
  LegalDocumentTextRepositoryImpl(this._remote);

  final LegalDocumentTextRemoteDataSource _remote;

  @override
  FutureEither<String> currentDocumentId({
    required String type,
    required String languageCode,
  }) => _run('currentDocumentId', () async {
    final json = await _remote.listCurrent(
      type: type,
      languageCode: languageCode,
    );
    final items = (json['items'] as List? ?? const []).whereType<DataMap>();
    final id = items.isEmpty ? null : items.first['document_id'];
    if (id is! String) throw const FormatException('no current document');
    return id;
  });

  @override
  FutureEither<LegalDocumentText> document({
    required String documentId,
    required String languageCode,
  }) => _run('document', () async {
    final json = await _remote.get(
      documentId: documentId,
      languageCode: languageCode,
    );
    return LegalDocumentText(
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  });

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Exception catch (error) {
      return Left(await error.toFailure(source: '$runtimeType.$operation'));
    }
  }
}
