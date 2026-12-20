import 'dart:async';

import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:client_preferences/src/features/legal_documents/domain/usecases/load_legal_document_use_case.dart';
import 'package:client_preferences/src/features/legal_documents/domain/usecases/load_legal_documents_use_case.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/blocs/legal_document/legal_document_bloc.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/blocs/legal_documents/legal_documents_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoadList extends Mock implements LoadLegalDocumentsUseCase {}

class _MockLoadDocument extends Mock implements LoadLegalDocumentUseCase {}

const _failure = NoConnectionFailure(source: 'test');

LegalDocumentDetails _details(String language) => LegalDocumentDetails(
  document: LegalDocument(
    code: 'terms',
    version: '1',
    title: 'Terms',
    summary: '',
    body: '',
    effectiveAt: DateTime.utc(2026),
  ),
  language: language,
);

void main() {
  setUpAll(
    () => registerFallbackValue(
      const LoadLegalDocumentParams(code: '', languageCode: ''),
    ),
  );

  group('LegalDocumentsBloc', () {
    late _MockLoadList load;

    setUp(() => load = _MockLoadList());

    test('Retry loads with the failure on screen', () async {
      when(() => load(any())).thenAnswer((_) async => const Left(_failure));
      final bloc = LegalDocumentsBloc(load)
        ..add(const LegalDocumentsEvent.started(languageCode: 'en'));
      await bloc.stream.firstWhere((s) => s.status.isError);
      expect(bloc.state.retryButton, ButtonStatus.enabled);

      final pending = Completer<Either<Failure, LegalDocumentsList>>();
      when(() => load(any())).thenAnswer((_) => pending.future);
      bloc.add(const LegalDocumentsEvent.retried(languageCode: 'en'));
      await pumpEventQueue();
      expect(bloc.state.retryButton, ButtonStatus.loading);
      expect(bloc.state.status.isError, isTrue);

      pending.complete(const Right(LegalDocumentsList(documents: [])));
      await bloc.stream.firstWhere((s) => s.status.isSuccess);
      expect(bloc.state.retryButton, ButtonStatus.enabled);
      expect(bloc.state.list, isNotNull);
      await bloc.close();
    });

    test('a Retry that fails again gives the button back', () async {
      when(() => load(any())).thenAnswer((_) async => const Left(_failure));
      final bloc = LegalDocumentsBloc(load)
        ..add(const LegalDocumentsEvent.started(languageCode: 'en'));
      await bloc.stream.firstWhere((s) => s.status.isError);

      bloc.add(const LegalDocumentsEvent.retried(languageCode: 'en'));
      await bloc.stream.firstWhere((s) => s.retryButton.isLoading);
      await bloc.stream.firstWhere((s) => !s.retryButton.isLoading);
      expect(bloc.state.retryButton, ButtonStatus.enabled);
      expect(bloc.state.status.isError, isTrue);
      await bloc.close();
    });
  });

  group('LegalDocumentBloc', () {
    late _MockLoadDocument load;

    setUp(() => load = _MockLoadDocument());

    test('Retry loads with the failure on screen', () async {
      when(() => load(any())).thenAnswer((_) async => const Left(_failure));
      final bloc = LegalDocumentBloc(load)
        ..add(
          const LegalDocumentEvent.started(code: 'terms', languageCode: 'en'),
        );
      await bloc.stream.firstWhere((s) => s.status.isError);

      final pending = Completer<Either<Failure, LegalDocumentDetails>>();
      when(() => load(any())).thenAnswer((_) => pending.future);
      bloc.add(
        const LegalDocumentEvent.retried(code: 'terms', languageCode: 'en'),
      );
      await pumpEventQueue();
      expect(bloc.state.retryButton, ButtonStatus.loading);
      expect(bloc.state.status.isError, isTrue);

      pending.complete(Right(_details('en')));
      await bloc.stream.firstWhere((s) => s.status.isSuccess);
      expect(bloc.state.retryButton, ButtonStatus.enabled);
      expect(bloc.state.details, _details('en'));
      await bloc.close();
    });

    test('a Retry that fails again gives the button back', () async {
      when(() => load(any())).thenAnswer((_) async => const Left(_failure));
      final bloc = LegalDocumentBloc(load)
        ..add(
          const LegalDocumentEvent.started(code: 'terms', languageCode: 'en'),
        );
      await bloc.stream.firstWhere((s) => s.status.isError);

      bloc.add(
        const LegalDocumentEvent.retried(code: 'terms', languageCode: 'en'),
      );
      await bloc.stream.firstWhere((s) => s.retryButton.isLoading);
      await bloc.stream.firstWhere((s) => !s.retryButton.isLoading);
      expect(bloc.state.retryButton, ButtonStatus.enabled);
      expect(bloc.state.status.isError, isTrue);
      await bloc.close();
    });

    test('another language is loaded with the document on screen', () async {
      when(() => load(any())).thenAnswer((_) async => Right(_details('en')));
      final bloc = LegalDocumentBloc(load)
        ..add(
          const LegalDocumentEvent.started(code: 'terms', languageCode: 'en'),
        );
      await bloc.stream.firstWhere((s) => s.status.isSuccess);
      expect(bloc.state.selectedLanguage, 'en');

      final pending = Completer<Either<Failure, LegalDocumentDetails>>();
      when(() => load(any())).thenAnswer((_) => pending.future);
      bloc.add(const LegalDocumentEvent.languageSelected('kk'));
      await pumpEventQueue();
      expect(bloc.state.selectedLanguage, 'kk');
      expect(bloc.state.loadingLanguage, 'kk');

      pending.complete(Right(_details('kk')));
      await bloc.stream.firstWhere((s) => s.loadingLanguage == null);

      expect(bloc.state.details, _details('kk'));
      expect(bloc.state.selectedLanguage, 'kk');
      final params =
          verify(() => load(captureAny())).captured.last
              as LoadLegalDocumentParams;
      expect(params.shown, _details('en'));
      await bloc.close();
    });

    test('a language that fails to load selects the shown one again', () async {
      when(() => load(any())).thenAnswer((_) async => Right(_details('en')));
      final bloc = LegalDocumentBloc(load)
        ..add(
          const LegalDocumentEvent.started(code: 'terms', languageCode: 'en'),
        );
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      when(() => load(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      bloc.add(const LegalDocumentEvent.languageSelected('kk'));
      await bloc.stream.firstWhere((s) => s.failureSerial == 1);

      expect(bloc.state.selectedLanguage, 'en');
      expect(bloc.state.details, _details('en'));
      await bloc.close();
    });
  });
}
