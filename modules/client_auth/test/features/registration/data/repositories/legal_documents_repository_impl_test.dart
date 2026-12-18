import 'package:client_auth/src/common/data/sample/sample_consent_catalog.dart';
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/datasources/sample_legal_documents_data_source.dart';
import 'package:client_auth/src/features/registration/data/models/consent_model.dart';
import 'package:client_auth/src/features/registration/data/repositories/legal_documents_repository_impl.dart';
import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements LegalDocumentsRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late LegalDocumentsRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = LegalDocumentsRepositoryImpl(remote);
  });

  test('maps every consent the data source lists', () async {
    when(() => remote.listConsents(languageCode: 'ru')).thenAnswer(
      (_) async => const [
        ConsentModel(
          id: 'terms',
          version: '2.1',
          title: 'Соглашение',
          isRequired: true,
        ),
        ConsentModel(
          id: 'news',
          version: '1.0',
          title: 'Новости',
          isRequired: false,
        ),
      ],
    );

    final result = await repository.currentConsents(languageCode: 'ru');

    expect(result.getOrElse(() => throw StateError('failed')), const [
      ConsentDocument(
        id: 'terms',
        title: 'Соглашение',
        version: '2.1',
        isRequired: true,
      ),
      ConsentDocument(
        id: 'news',
        title: 'Новости',
        version: '1.0',
        isRequired: false,
      ),
    ]);
  });

  test('an exception becomes a failure', () async {
    when(
      () => remote.listConsents(languageCode: 'ru'),
    ).thenThrow(Exception('boom'));

    final result = await repository.currentConsents(languageCode: 'ru');

    expect(result.isLeft(), isTrue);
  });

  group('on the sample data source', () {
    late SampleConsentCatalog catalog;
    late SampleLegalDocumentsDataSource sample;
    late LegalDocumentsRepositoryImpl onSample;

    setUp(() {
      catalog = SampleConsentCatalog();
      sample = SampleLegalDocumentsDataSource(catalog);
      onSample = LegalDocumentsRepositoryImpl(sample);
    });

    test('lists two required consents and an optional one', () async {
      final consents = (await onSample.currentConsents(
        languageCode: 'en',
      )).getOrElse(() => throw StateError('failed'));

      expect(
        [for (final c in consents) (c.id, c.isRequired)],
        [
          (SampleConsentCatalog.terms, true),
          (SampleConsentCatalog.privacy, true),
          (SampleConsentCatalog.news, false),
        ],
      );
      expect(consents.every((c) => c.version == '1.0'), isTrue);
    });

    test('titles follow the language, and fall back to English', () async {
      final ru = (await onSample.currentConsents(
        languageCode: 'ru',
      )).getOrElse(() => throw StateError('failed'));
      final other = (await onSample.currentConsents(
        languageCode: 'fr',
      )).getOrElse(() => throw StateError('failed'));

      expect(ru.first.title, 'Условия использования');
      expect(other.first.title, 'Terms of Service');
    });

    test('a replaced catalog and version are listed', () async {
      catalog
        ..currentVersion = '3.0'
        ..consents = const [
          SampleConsent(
            id: 'only',
            isRequired: false,
            titles: {'en': 'Only'},
          ),
        ];

      final consents = (await onSample.currentConsents(
        languageCode: 'en',
      )).getOrElse(() => throw StateError('failed'));

      expect(consents, const [
        ConsentDocument(
          id: 'only',
          title: 'Only',
          version: '3.0',
          isRequired: false,
        ),
      ]);
    });

    test('a queued failure becomes a failure', () async {
      sample.behavior.failNext(
        SampleLegalDocumentsDataSource.listConsentsOp,
        statusCode: 503,
        errorCode: 'SERVICE_UNAVAILABLE',
      );

      final result = await onSample.currentConsents(languageCode: 'en');

      expect(result.isLeft(), isTrue);
    });
  });
}
