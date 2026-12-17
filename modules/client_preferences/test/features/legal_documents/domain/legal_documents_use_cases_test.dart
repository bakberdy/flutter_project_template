import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_summary.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_translation.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_upcoming.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart';
import 'package:client_preferences/src/features/legal_documents/domain/usecases/load_legal_document_use_case.dart';
import 'package:client_preferences/src/features/legal_documents/domain/usecases/load_legal_documents_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements LegalDocumentsRepository {}

final _effectiveAt = DateTime.utc(2026, 11, 30, 19);
final _upcoming = LegalDocumentUpcoming(
  documentId: 'next',
  version: '2.0',
  effectiveAt: DateTime.utc(2026, 12, 30, 19),
);

LegalDocumentSummary _summary(String type, {LegalDocumentUpcoming? upcoming}) =>
    LegalDocumentSummary(
      documentId: type,
      documentType: type,
      version: '1.0',
      title: type,
      effectiveAt: _effectiveAt,
      upcoming: upcoming,
    );

LegalDocument _document({
  String status = 'effective',
  String language = 'ru',
  List<String> translations = const ['kk', 'en'],
}) => LegalDocument(
  documentId: 'id-$language',
  documentType: 'privacy_policy',
  language: language,
  version: '1.0',
  status: status,
  title: 'Title',
  summary: 'Summary',
  body: 'Body',
  effectiveAt: _effectiveAt,
  translations: [
    for (final code in translations)
      LegalDocumentTranslation(language: code, documentId: 'id-$code'),
  ],
);

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  void answerList(Either<Failure, LegalDocumentsList> answer) => when(
    () => repository.list(languageCode: any(named: 'languageCode')),
  ).thenAnswer((_) async => answer);

  test('the main documents come first, an unknown type last', () async {
    answerList(
      Right(
        LegalDocumentsList(
          isSaved: true,
          documents: [
            for (final type in [
              'new_type',
              'consent_c5_marketing',
              'community_rules',
              'privacy_policy',
              'terms_of_service',
            ])
              _summary(type),
          ],
        ),
      ),
    );

    final result = await LoadLegalDocumentsUseCase(repository)('ru');
    final list = result.fold((_) => null, (value) => value);

    expect(list?.documents.map((document) => document.documentType), [
      'terms_of_service',
      'privacy_policy',
      'community_rules',
      'consent_c5_marketing',
      'new_type',
    ]);
    expect(list?.isSaved, isTrue);
  });

  group('the notice of the next version (BRQ-14 A3)', () {
    Future<LegalDocumentDetails?> load(LegalDocumentDetails details) async {
      when(
        () => repository.document(
          documentType: 'privacy_policy',
          documentId: 'id-ru',
          languageCode: 'ru',
        ),
      ).thenAnswer((_) async => Right(details));
      final result = await LoadLegalDocumentUseCase(repository)(
        const LoadLegalDocumentParams(
          documentType: 'privacy_policy',
          documentId: 'id-ru',
          languageCode: 'ru',
        ),
      );
      return result.fold((_) => null, (value) => value);
    }

    setUp(
      () => answerList(
        Right(
          LegalDocumentsList(
            documents: [
              _summary('terms_of_service'),
              _summary('privacy_policy', upcoming: _upcoming),
            ],
          ),
        ),
      ),
    );

    test('comes with the version in force', () async {
      final details = await load(LegalDocumentDetails(document: _document()));
      expect(details?.upcoming, _upcoming);
    });

    test('not on the announced version itself', () async {
      final details = await load(
        LegalDocumentDetails(document: _document(status: 'announced')),
      );
      expect(details?.upcoming, isNull);
    });

    test('not on a saved document', () async {
      final details = await load(
        LegalDocumentDetails(document: _document(), isSaved: true),
      );
      expect(details?.isSaved, isTrue);
      expect(details?.upcoming, isNull);
    });

    test('a failed list leaves the document without it', () async {
      answerList(const Left(TimeoutFailure(source: 'test')));
      final details = await load(LegalDocumentDetails(document: _document()));
      expect(details?.document, _document());
      expect(details?.upcoming, isNull);
    });
  });

  group('the languages of a document (BRQ-14 S2.1, R4)', () {
    List<String> languages(LegalDocument document, String interface) => [
      for (final item in document.languagesFor(interface)) item.language,
    ];

    test('Russian and Kazakh, the interface language first', () {
      expect(languages(_document(), 'ru'), ['ru', 'kk']);
      expect(
        languages(_document(language: 'kk', translations: ['ru', 'en']), 'kk'),
        ['kk', 'ru'],
      );
    });

    test('English only in the English interface', () {
      expect(
        languages(_document(language: 'en', translations: ['kk', 'ru']), 'en'),
        ['en', 'ru', 'kk'],
      );
    });

    test('a language without a text is left out', () {
      expect(languages(_document(translations: []), 'en'), ['ru']);
    });
  });
}
