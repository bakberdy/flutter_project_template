import 'package:client_auth/src/features/registration/data/api/registration_api.dart'
    as api;
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/repositories/legal_documents_repository_impl.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements LegalDocumentsRemoteDataSource {}

api.LegalDocumentSummary _summary(api.LegalDocumentType type, String title) =>
    api.LegalDocumentSummary(
      documentId: 'id-${type.value}',
      documentType: type,
      language: api.Language.ru,
      version: '2.1',
      status: api.LegalDocumentStatus.effective,
      title: title,
      effectiveAt: DateTime.utc(2026),
      isAuthoritative: true,
      upcoming: null,
    );

void main() {
  late _MockRemote remote;
  late LegalDocumentsRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = LegalDocumentsRepositoryImpl(remote);
  });

  test('maps the registration types and skips the others', () async {
    when(() => remote.listCurrent(languageCode: 'ru')).thenAnswer(
      (_) async => api.LegalDocumentPageResponse(
        items: [
          _summary(api.LegalDocumentType.termsOfService, 'Соглашение'),
          _summary(api.LegalDocumentType.communityRules, 'Правила'),
          _summary(api.LegalDocumentType.consentC5Marketing, 'Реклама'),
        ],
        pagination: const api.PaginationMeta(
          page: 1,
          limit: 100,
          totalItems: 3,
          totalPages: 1,
          hasNext: false,
          hasPrevious: false,
        ),
      ),
    );

    final result = await repository.currentDocuments(languageCode: 'ru');
    final documents = result.getOrElse(() => throw StateError('failed'));

    expect(
      [for (final d in documents) d.type],
      [
        LegalDocumentType.termsOfService,
        LegalDocumentType.consentC5Marketing,
      ],
    );
    expect(documents.first.version, '2.1');
    expect(documents.first.title, 'Соглашение');
  });

  test('an exception becomes a failure', () async {
    when(
      () => remote.listCurrent(languageCode: 'ru'),
    ).thenThrow(Exception('boom'));

    final result = await repository.currentDocuments(languageCode: 'ru');

    expect(result.isLeft(), isTrue);
  });
}
