import 'package:client_auth/src/features/auth/data/storage/in_memory_registration_token_holder.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/failures/consent_required_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/identity_already_registered_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../support/registration_harness.dart';

/// 2026-11-27 10:00 in Asia/Almaty (UTC+5).
final _now = DateTime.utc(2026, 11, 27, 5);

Failure? _failure<T>(Either<Failure, T> result) =>
    result.fold((failure) => failure, (_) => null);

void main() {
  setUpAll(RegistrationHarness.setUpAll);

  group('LoadRegistrationDataUseCase', () {
    late MockLegalDocumentsRepository legalDocuments;

    setUp(() {
      legalDocuments = MockLegalDocumentsRepository();
      when(() => legalDocuments.currentDocuments(languageCode: 'kk'))
          .thenAnswer((_) async => Right(currentDocuments));
    });

    test('loads the documents in the language', () async {
      final result = await LoadRegistrationDataUseCase(legalDocuments)('kk');

      expect(result, Right<Failure, Object>(registrationData()));
    });

    test('passes a repository failure on', () async {
      const failure = NoConnectionFailure(source: 'test');
      when(() => legalDocuments.currentDocuments(languageCode: 'kk'))
          .thenAnswer((_) async => const Left(failure));

      final result = await LoadRegistrationDataUseCase(legalDocuments)('kk');

      expect(_failure(result), failure);
    });

    test('fails without a current consent document', () async {
      final withoutPrivacy = [
        for (final document in currentDocuments)
          if (document.type != LegalDocumentType.privacyPolicy) document,
      ];
      when(() => legalDocuments.currentDocuments(languageCode: 'kk'))
          .thenAnswer((_) async => Right(withoutPrivacy));

      final result = await LoadRegistrationDataUseCase(legalDocuments)('kk');

      expect(_failure(result), isA<InvalidResponseFailure>());
    });
  });

  group('RegisterUserUseCase', () {
    late MockRegistrationRepository repository;
    late RegistrationTokenHolder tokenHolder;

    setUp(() {
      repository = MockRegistrationRepository();
      tokenHolder = InMemoryRegistrationTokenHolder()
        ..hold(registrationToken(_now));
      when(() => repository.register(any()))
          .thenAnswer((_) async => const Right('user-1'));
    });

    RegisterUserParams params({
      bool c1Granted = true,
      bool c5Granted = false,
      String displayName = 'Aigerim',
    }) => RegisterUserParams(
      c1Granted: c1Granted,
      c5Granted: c5Granted,
      documents: currentDocuments,
      displayName: displayName,
    );

    Future<Either<Failure, String>> register(RegisterUserParams params) =>
        withClock(
          Clock.fixed(_now),
          () => RegisterUserUseCase(repository, tokenHolder)(params),
        );

    RegistrationSubmission sent() =>
        verify(() => repository.register(captureAny())).captured.single
            as RegistrationSubmission;

    test('sends nothing without C1', () async {
      final result = await register(params(c1Granted: false));

      expect(_failure(result), isA<ConsentRequiredFailure>());
      verifyNever(() => repository.register(any()));
    });

    test('C1 only sends the C1 documents, without C5', () async {
      await register(params());

      final submission = sent();
      expect(submission.c5Granted, isFalse);
      expect(
        [for (final d in submission.documents) d.type],
        [
          LegalDocumentType.termsOfService,
          LegalDocumentType.privacyPolicy,
          LegalDocumentType.personalDataConsent,
        ],
      );
    });

    test('a ticked C5 adds the marketing consent document', () async {
      await register(params(c5Granted: true));

      final submission = sent();
      expect(submission.c5Granted, isTrue);
      expect([
        for (final d in submission.documents) d.type,
      ], contains(LegalDocumentType.consentC5Marketing));
      expect(submission.documents, hasLength(4));
      expect(
        submission.documents.every((document) => document.version == '1.0'),
        isTrue,
      );
    });

    final ending = <String, Failure>{
      'IDENTITY_ALREADY_REGISTERED': const IdentityAlreadyRegisteredFailure(
        source: 'x',
      ),
      'session not saved': const RegistrationSessionNotSavedFailure(
        source: 'x',
      ),
    };
    for (final MapEntry(key: name, value: failure) in ending.entries) {
      test('$name clears the held token', () async {
        when(() => repository.register(any()))
            .thenAnswer((_) async => Left(failure));

        final result = await register(params());

        expect(_failure(result), failure);
        expect(tokenHolder.current, isNull);
      });
    }

    final names = <String, Matcher?>{
      '': isA<DisplayNameTooShortFailure>(),
      '   ': isA<DisplayNameTooShortFailure>(),
      'A': isA<DisplayNameTooShortFailure>().having(
        (f) => f.minLength,
        'minLength',
        2,
      ),
      ' A ': isA<DisplayNameTooShortFailure>(),
      'Ab': null,
      'A' * 40: null,
      '  ${'A' * 40}  ': null,
      'A' * 41: isA<DisplayNameTooLongFailure>().having(
        (f) => f.maxLength,
        'maxLength',
        40,
      ),
    };
    for (final MapEntry(key: name, value: matcher) in names.entries) {
      test('a ${name.length}-character name "$name"', () async {
        final result = await register(params(displayName: name));

        if (matcher == null) {
          expect(result.isRight(), isTrue);
          expect(sent().displayName, name.trim());
        } else {
          expect(_failure(result), matcher);
          verifyNever(() => repository.register(any()));
        }
      });
    }

    test('sends the held token', () async {
      await register(params());

      expect(sent().registrationToken, 'r' * 32);
    });

    test('success clears the redeemed token', () async {
      final result = await register(params());

      expect(result, const Right<Failure, String>('user-1'));
      expect(tokenHolder.current, isNull);
    });

    test('sends nothing without a held token', () async {
      tokenHolder.clear();

      final result = await register(params());

      expect(_failure(result), isA<RegistrationTokenInvalidFailure>());
      verifyNever(() => repository.register(any()));
    });

    test('a refused token is cleared', () async {
      when(() => repository.register(any())).thenAnswer(
        (_) async => const Left(RegistrationTokenInvalidFailure(source: 'x')),
      );

      final result = await register(params());

      expect(_failure(result), isA<RegistrationTokenInvalidFailure>());
      expect(tokenHolder.current, isNull);
    });

    test('another refusal keeps the token for a retry', () async {
      when(() => repository.register(any())).thenAnswer(
        (_) async => const Left(DisplayNameNotAllowedFailure(source: 'x')),
      );

      final result = await register(params());

      expect(_failure(result), isA<DisplayNameNotAllowedFailure>());
      expect(
        withClock(Clock.fixed(_now), () => tokenHolder.current),
        isNotNull,
      );
    });
  });

  group('analytics', () {
    late _MockAnalyticsProvider analytics;
    late MockRegistrationRepository repository;
    late RegistrationTokenHolder tokenHolder;

    setUpAll(() {
      registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    });

    setUp(() {
      analytics = _MockAnalyticsProvider();
      when(() => analytics.track(any())).thenAnswer((_) async {});
      Analytics.initialize([analytics]);
      repository = MockRegistrationRepository();
      tokenHolder = InMemoryRegistrationTokenHolder()
        ..hold(registrationToken(_now));
    });

    tearDown(() => Analytics.initialize([]));

    final params = RegisterUserParams(
      c1Granted: true,
      c5Granted: true,
      documents: currentDocuments,
      displayName: 'Aigerim',
    );

    Future<AnalyticsEvent> tracked() async {
      await withClock(
        Clock.fixed(_now),
        () => RegisterUserUseCase(repository, tokenHolder)(params),
      );
      await pumpEventQueue();
      return verify(() => analytics.track(captureAny())).captured.single
          as AnalyticsEvent;
    }

    test('success carries only c5_granted', () async {
      when(() => repository.register(any()))
          .thenAnswer((_) async => const Right('user-1'));

      final event = await tracked();

      expect(event.name, 'registration_register_user_usecase_success');
      expect(event.properties, const {'c5_granted': true});
    });

    test('a failure carries no name, token or id', () async {
      when(() => repository.register(any())).thenAnswer(
        (_) async =>
            Left(registrationBackendFailure('DISPLAY_NAME_NOT_ALLOWED')),
      );

      final event = await tracked();

      expect(event.name, 'registration_register_user_usecase_failure');
      final values = '${event.properties}';
      for (final secret in [
        'Aigerim',
        'r' * 32,
        'user-1',
      ]) {
        expect(values, isNot(contains(secret)));
      }
      expect(
        event.properties?[AnalyticsPropertyKeys.errorCode],
        'DISPLAY_NAME_NOT_ALLOWED',
      );
    });
  });
}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}
