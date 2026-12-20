import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart';
import 'package:client_auth/src/common/data/models/legal_document_text_model/legal_document_text_model.dart';
import 'package:client_auth/src/common/data/repositories/legal_document_text_repository_impl.dart';
import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:client_auth/src/common/domain/repositories/legal_document_text_repository.dart';
import 'package:client_auth/src/common/domain/usecases/load_legal_document_text_use_case.dart';
import 'package:client_auth/src/common/presentation/blocs/legal_document_text/legal_document_text_bloc.dart';
import 'package:client_test_support/src/client_auth/sample/sample_consent_catalog.dart';
import 'package:client_test_support/src/client_auth/sample/sample_legal_document_text_data_source.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements LegalDocumentTextRemoteDataSource {}

class _MockRepository extends Mock implements LegalDocumentTextRepository {}

const _params = LoadLegalDocumentTextParams(
  documentId: 'doc-1',
  languageCode: 'kk',
);

void main() {
  group('LegalDocumentTextRepositoryImpl', () {
    late _MockRemote remote;
    late LegalDocumentTextRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = LegalDocumentTextRepositoryImpl(remote);
    });

    test('maps the document text', () async {
      when(
        () => remote.getCurrent(documentId: 'doc-1', languageCode: 'kk'),
      ).thenAnswer(
        (_) async =>
            const LegalDocumentTextModel(title: 'T', summary: 'S', body: 'B'),
      );

      final result = await repository.document(
        documentId: 'doc-1',
        languageCode: 'kk',
      );

      expect(
        result.getOrElse(() => throw StateError('failed')),
        const LegalDocumentTextModel(title: 'T', summary: 'S', body: 'B'),
      );
    });
  });

  group('on the sample data source', () {
    late SampleLegalDocumentTextDataSource sample;
    late LegalDocumentTextRepositoryImpl repository;

    setUp(() {
      sample = SampleLegalDocumentTextDataSource(SampleConsentCatalog());
      repository = LegalDocumentTextRepositoryImpl(sample);
    });

    test('a consent has a text in the asked language', () async {
      final ru = await repository.document(
        documentId: SampleConsentCatalog.terms,
        languageCode: 'ru',
      );
      final kk = await repository.document(
        documentId: SampleConsentCatalog.terms,
        languageCode: 'kk',
      );

      expect(
        ru.getOrElse(() => throw StateError('failed')).title,
        'Условия использования',
      );
      expect(
        kk.getOrElse(() => throw StateError('failed')).title,
        'Қолдану шарттары',
      );
      expect(sample.askedIds, [
        SampleConsentCatalog.terms,
        SampleConsentCatalog.terms,
      ]);
    });

    test('an unknown language reads in English', () async {
      final result = await repository.document(
        documentId: SampleConsentCatalog.privacy,
        languageCode: 'fr',
      );

      expect(
        result.getOrElse(() => throw StateError('failed')).title,
        'Privacy Policy',
      );
    });

    test('an id no consent has is a failure', () async {
      final result = await repository.document(
        documentId: 'nothing',
        languageCode: 'en',
      );

      expect(result.isLeft(), isTrue);
    });
  });

  group('LegalDocumentText', () {
    test('the content is the summary, then the full text', () {
      expect(
        const LegalDocumentText(title: 'T', summary: 'S', body: 'B').content,
        'S\n\nB',
      );
      expect(
        const LegalDocumentText(title: 'T', summary: '', body: 'B').content,
        'B',
      );
    });

    test('a document with no title takes the fallback', () {
      expect(
        const LegalDocumentText(title: '', summary: '', body: '').titleOr('F'),
        'F',
      );
      expect(
        const LegalDocumentText(title: 'T', summary: '', body: '').titleOr('F'),
        'T',
      );
    });
  });

  group('LoadLegalDocumentTextUseCase', () {
    late _MockRepository repository;
    late LoadLegalDocumentTextUseCase useCase;
    const text = LegalDocumentText(title: 'T', summary: 'S', body: 'B');

    setUp(() {
      repository = _MockRepository();
      useCase = LoadLegalDocumentTextUseCase(repository);
    });

    test('reads the document of the id', () async {
      when(
        () => repository.document(documentId: 'doc-1', languageCode: 'kk'),
      ).thenAnswer((_) async => const Right(text));

      expect(await useCase(_params), const Right<Failure, Object>(text));
    });

    test('a failed read is a failure', () async {
      when(
        () => repository.document(documentId: 'doc-1', languageCode: 'kk'),
      ).thenAnswer(
        (_) async => const Left(InvalidResponseFailure(source: 'test')),
      );

      expect((await useCase(_params)).isLeft(), isTrue);
    });
  });

  group('LegalDocumentTextBloc', () {
    test('a failed load ends in the error status with no text', () async {
      final repository = _MockRepository();
      when(
        () => repository.document(
          documentId: any(named: 'documentId'),
          languageCode: any(named: 'languageCode'),
        ),
      ).thenAnswer(
        (_) async => const Left(InvalidResponseFailure(source: 'test')),
      );
      final bloc = LegalDocumentTextBloc(
        LoadLegalDocumentTextUseCase(repository),
      );
      final states = bloc.stream.take(2).toList();

      bloc.add(
        const LegalDocumentTextEvent.started(
          documentId: 'doc-1',
          languageCode: 'kk',
        ),
      );

      expect(await states, [
        const LegalDocumentTextState(status: StateStatus.loading()),
        const LegalDocumentTextState(
          status: StateStatus.error(InvalidResponseFailure(source: 'test')),
        ),
      ]);
      await bloc.close();
    });
  });
}
