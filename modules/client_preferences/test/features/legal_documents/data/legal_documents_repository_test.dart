// The last downloaded version is shown without a connection (BRQ-14 A4).
import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_local_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/datasources/published_legal_documents_remote_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/repositories/legal_documents_repository_impl.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock
    implements PublishedLegalDocumentsRemoteDataSource {}

class _MockStorage extends Mock implements LocalStorage {}

DataMap _document({String version = '1.0', String status = 'effective'}) => {
  'document_id': 'id-$version',
  'document_type': 'privacy_policy',
  'language': 'ru',
  'version': version,
  'status': status,
  'title': 'Политика',
  'summary': 'Коротко $version',
  'body': 'Текст $version',
  'effective_at': '2026-11-30T19:00:00Z',
  'translations': [
    {'language': 'kk', 'document_id': 'kk-$version', 'is_authoritative': true},
  ],
};

DataMap _list({DataMap? upcoming}) => {
  'items': [
    {
      'document_id': 'id-1.0',
      'document_type': 'privacy_policy',
      'language': 'ru',
      'version': '1.0',
      'status': 'effective',
      'title': 'Политика',
      'effective_at': '2026-11-30T19:00:00Z',
      'is_authoritative': true,
      'upcoming': upcoming,
    },
  ],
};

final _offline = fakeClientOfflineError();

void main() {
  late _MockRemote remote;
  late Map<String, String> stored;
  late _MockStorage storage;
  late LegalDocumentsRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    stored = {};
    storage = _MockStorage();
    when(() => storage.read(key: any(named: 'key'))).thenAnswer(
      (invocation) async => stored[invocation.namedArguments[#key]],
    );
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      stored[invocation.namedArguments[#key] as String] =
          invocation.namedArguments[#value] as String;
    });
    repository = LegalDocumentsRepositoryImpl(
      remote,
      LegalDocumentsLocalDataSourceImpl(storage),
    );
  });

  void answerDocument(Future<DataMap> Function() answer) => when(
    () => remote.get(
      documentId: any(named: 'documentId'),
      languageCode: any(named: 'languageCode'),
    ),
  ).thenAnswer((_) => answer());

  void answerList(Future<DataMap> Function() answer) => when(
    () => remote.listCurrent(languageCode: any(named: 'languageCode')),
  ).thenAnswer((_) => answer());

  Future<LegalDocumentDetails?> open({
    String id = 'id-1.0',
    String language = 'ru',
  }) async {
    final result = await repository.document(
      documentType: 'privacy_policy',
      documentId: id,
      languageCode: language,
    );
    return result.fold((_) => null, (details) => details);
  }

  test('reads a document of the contract', () async {
    answerDocument(() async => _document());

    final details = await open();

    expect(details?.isSaved, isFalse);
    expect(details?.document.version, '1.0');
    expect(details?.document.effectiveAt, DateTime.utc(2026, 11, 30, 19));
    final translation = details?.document.translations.single;
    expect((translation?.language, translation?.documentId), ('kk', 'kk-1.0'));
  });

  test('without a connection the downloaded version is shown', () async {
    answerDocument(() async => _document());
    await open();
    answerDocument(() async => throw _offline);

    final details = await open();

    expect(details?.isSaved, isTrue);
    expect(details?.document.body, 'Текст 1.0');
  });

  test('the last downloaded version wins over the one asked for', () async {
    answerDocument(() async => _document());
    await open();
    answerDocument(() async => throw _offline);

    final details = await open(id: 'id-2.0');

    expect(details?.document.version, '1.0');
  });

  test('an announced version does not replace the one in force', () async {
    answerDocument(() async => _document());
    await open();
    answerDocument(() async => _document(version: '2.0', status: 'announced'));
    await open(id: 'id-2.0');
    answerDocument(() async => throw _offline);

    expect((await open())?.document.version, '1.0');
  });

  test('another language is not a saved version of this one', () async {
    answerDocument(() async => _document());
    await open();
    answerDocument(() async => throw _offline);

    final result = await repository.document(
      documentType: 'privacy_policy',
      documentId: 'kk-1.0',
      languageCode: 'kk',
    );

    expect(result.fold((f) => f, (_) => null), isA<NoConnectionFailure>());
  });

  test('a server error does not show the saved version', () async {
    answerDocument(() async => _document());
    await open();
    answerDocument(
      () async => throw fakeClientApiError(path: '/v1/legal-documents'),
    );

    expect(await open(), isNull);
  });

  test('a storage that cannot write does not lose the answer', () async {
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenThrow(Exception('full'));
    answerDocument(() async => _document());

    expect((await open())?.document.version, '1.0');
  });

  test('a damaged saved copy is the offline failure', () async {
    answerDocument(() async => _document());
    await open();
    stored.updateAll((_, _) => '{broken');
    answerDocument(() async => throw _offline);

    expect(await open(), isNull);
  });

  test('a response outside the contract is an invalid response', () async {
    answerList(() async => {'items': null});

    final result = await repository.list(languageCode: 'ru');

    expect(result.fold((f) => f, (_) => null), isA<InvalidResponseFailure>());
  });

  test('the list keeps the announced version and works offline', () async {
    answerList(
      () async => _list(
        upcoming: {
          'document_id': 'id-2.0',
          'version': '2.0',
          'announced_at': '2026-12-01T00:00:00Z',
          'effective_at': '2026-12-20T19:00:00Z',
          'requires_reconsent': false,
        },
      ),
    );
    await repository.list(languageCode: 'ru');
    answerList(() async => throw _offline);

    final result = await repository.list(languageCode: 'ru');
    final list = result.fold((_) => null, (value) => value);

    expect(list?.isSaved, isTrue);
    expect(list?.documents.single.upcoming?.version, '2.0');
  });
}
