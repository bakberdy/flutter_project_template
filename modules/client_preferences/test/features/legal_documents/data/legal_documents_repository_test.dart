// The last downloaded document is shown without a connection.
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

T? ok<T>(Either<Failure, T> result) =>
    result.fold((_) => null, (value) => value);

void main() {
  late LegalDocumentsRepository repository;
  late SampleLegalDocumentsDataSource source;

  setUp(() async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    repository = sl<LegalDocumentsRepository>();
    source = sl<SampleLegalDocumentsDataSource>();
  });

  test('the list is downloaded, then served saved when offline', () async {
    final fresh = ok(await repository.list(languageCode: 'en'));
    expect(fresh?.isSaved, isFalse);
    expect(fresh?.documents.map((d) => d.code), ['terms', 'privacy']);

    source.calls.failNextOffline(SampleLegalDocumentsDataSource.listOp);
    final saved = ok(await repository.list(languageCode: 'en'));
    expect(saved?.isSaved, isTrue);
    expect(saved?.documents.length, 2);
  });

  test('a document never downloaded is a failure offline', () async {
    source.calls.failNextOffline(SampleLegalDocumentsDataSource.getOp);
    final result = await repository.document(code: 'terms', languageCode: 'en');
    expect(result.isLeft(), isTrue);
  });

  test('a document is saved per language', () async {
    await repository.document(code: 'terms', languageCode: 'en');
    source.calls.failNextOffline(SampleLegalDocumentsDataSource.getOp);
    final russian = await repository.document(
      code: 'terms',
      languageCode: 'ru',
    );
    expect(russian.isLeft(), isTrue);
    source.calls.failNextOffline(SampleLegalDocumentsDataSource.getOp);
    final english = await repository.document(
      code: 'terms',
      languageCode: 'en',
    );
    expect(ok(english)?.isSaved, isTrue);
  });

  test('an unknown document is a backend failure, not served saved', () async {
    final result = await repository.document(code: 'nope', languageCode: 'en');
    expect(result.fold<Object?>((f) => f, (_) => null), isA<BackendFailure>());
  });
}
