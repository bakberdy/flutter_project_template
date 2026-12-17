import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart';
import 'package:client_auth/src/common/data/repositories/legal_document_text_repository_impl.dart';
import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:client_auth/src/common/domain/repositories/legal_document_text_repository.dart';
import 'package:client_auth/src/common/domain/usecases/load_legal_document_text_use_case.dart';
import 'package:client_auth/src/common/presentation/blocs/legal_document_text_cubit.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements LegalDocumentTextRemoteDataSource {}

class _MockRepository extends Mock implements LegalDocumentTextRepository {}

const _params = LoadLegalDocumentTextParams(
  type: 'terms_of_service',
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

    test('reads the id of the first current document', () async {
      when(
        () => remote.listCurrent(type: 'terms_of_service', languageCode: 'kk'),
      ).thenAnswer(
        (_) async => {
          'items': [
            {'document_id': 'doc-1'},
          ],
        },
      );

      final result = await repository.currentDocumentId(
        type: 'terms_of_service',
        languageCode: 'kk',
      );

      expect(result, const Right<Failure, String>('doc-1'));
    });

    test('no current document is a failure', () async {
      when(
        () => remote.listCurrent(type: 'terms_of_service', languageCode: 'kk'),
      ).thenAnswer((_) async => {'items': <Object>[]});

      final result = await repository.currentDocumentId(
        type: 'terms_of_service',
        languageCode: 'kk',
      );

      expect(result.isLeft(), isTrue);
    });

    test('maps the document text', () async {
      when(
        () => remote.get(documentId: 'doc-1', languageCode: 'kk'),
      ).thenAnswer(
        (_) async => {'title': 'T', 'summary': 'S', 'body': 'B'},
      );

      final result = await repository.document(
        documentId: 'doc-1',
        languageCode: 'kk',
      );

      expect(
        result.getOrElse(() => throw StateError('failed')),
        const LegalDocumentText(title: 'T', summary: 'S', body: 'B'),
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

    test('finds the id, then reads the document', () async {
      when(
        () => repository.currentDocumentId(
          type: 'terms_of_service',
          languageCode: 'kk',
        ),
      ).thenAnswer((_) async => const Right('doc-1'));
      when(
        () => repository.document(documentId: 'doc-1', languageCode: 'kk'),
      ).thenAnswer((_) async => const Right(text));

      expect(await useCase(_params), const Right<Failure, Object>(text));
    });

    test('a failed id lookup reads nothing', () async {
      when(
        () => repository.currentDocumentId(
          type: 'terms_of_service',
          languageCode: 'kk',
        ),
      ).thenAnswer(
        (_) async => const Left(InvalidResponseFailure(source: 'test')),
      );

      expect((await useCase(_params)).isLeft(), isTrue);
      verifyNever(
        () => repository.document(
          documentId: any(named: 'documentId'),
          languageCode: any(named: 'languageCode'),
        ),
      );
    });
  });

  group('LegalDocumentTextCubit', () {
    test('emits the text, or null text on failure', () async {
      final repository = _MockRepository();
      when(
        () => repository.currentDocumentId(
          type: any(named: 'type'),
          languageCode: any(named: 'languageCode'),
        ),
      ).thenAnswer(
        (_) async => const Left(InvalidResponseFailure(source: 'test')),
      );
      final cubit = LegalDocumentTextCubit(
        LoadLegalDocumentTextUseCase(repository),
      );

      await cubit.load(type: 'terms_of_service', languageCode: 'kk');

      expect(
        cubit.state,
        const LegalDocumentTextState(loading: false),
      );
      await cubit.close();
    });
  });
}
