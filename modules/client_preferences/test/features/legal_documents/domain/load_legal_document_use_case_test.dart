import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart';
import 'package:client_preferences/src/features/legal_documents/domain/usecases/load_legal_document_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements LegalDocumentsRepository {}

LegalDocumentDetails _details(String language) => LegalDocumentDetails(
  document: LegalDocument(
    code: 'terms',
    language: language,
    version: '1',
    title: 'Terms',
    summary: '',
    body: '',
    effectiveAt: DateTime.utc(2026),
  ),
);

void main() {
  late _MockRepository repository;
  late LoadLegalDocumentUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    useCase = LoadLegalDocumentUseCase(repository);
  });

  test('the language on screen is returned without a request', () async {
    final shown = _details('ru');

    final result = await useCase(
      LoadLegalDocumentParams(code: 'terms', languageCode: 'ru', shown: shown),
    );

    expect(result, Right<Never, LegalDocumentDetails>(shown));
    verifyZeroInteractions(repository);
  });

  test('another language is requested', () async {
    when(
      () => repository.document(code: 'terms', languageCode: 'kk'),
    ).thenAnswer((_) async => Right(_details('kk')));

    final result = await useCase(
      LoadLegalDocumentParams(
        code: 'terms',
        languageCode: 'kk',
        shown: _details('ru'),
      ),
    );

    expect(result.isRight(), isTrue);
    verify(
      () => repository.document(code: 'terms', languageCode: 'kk'),
    ).called(1);
  });
}
