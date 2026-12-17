import 'package:client_auth/src/features/auth/data/storage/in_memory_registration_token_holder.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/failures/consent_required_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/identity_already_registered_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_age.dart';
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

/// 17 years and 364 days before 2026-11-27.
final _almost18 = DateTime(2008, 11, 28);

/// 18 years exactly on 2026-11-27.
final _exactly18 = DateTime(2008, 11, 27);

Failure? _failure<T>(Either<Failure, T> result) =>
    result.fold((failure) => failure, (_) => null);

void main() {
  setUpAll(RegistrationHarness.setUpAll);

  group('RegistrationAge (R10, AC10)', () {
    test('17 years 364 days is under 18; 18 today is an adult', () {
      expect(RegistrationAge.isAdultAt(_almost18, _now), isFalse);
      expect(RegistrationAge.isAdultAt(_exactly18, _now), isTrue);
    });

    test('counts on the Asia/Almaty date, not the device date', () {
      // 2026-11-26 19:00 UTC is already 2026-11-27 00:00 in Almaty.
      expect(
        RegistrationAge.isAdultAt(_exactly18, DateTime.utc(2026, 11, 26, 19)),
        isTrue,
      );
      // 2026-11-26 18:59 UTC is still 2026-11-26 23:59 in Almaty.
      expect(
        RegistrationAge.isAdultAt(
          _exactly18,
          DateTime.utc(2026, 11, 26, 18, 59),
        ),
        isFalse,
      );
    });

    test('a 29 February birthday is reached on 1 March', () {
      final leap = DateTime(2008, 2, 29);
      expect(
        RegistrationAge.isAdultAt(leap, DateTime.utc(2026, 2, 28, 12)),
        isFalse,
      );
      expect(
        RegistrationAge.isAdultAt(leap, DateTime.utc(2026, 3, 1, 12)),
        isTrue,
      );
    });
  });

  group('LoadRegistrationDataUseCase', () {
    late MockLegalDocumentsRepository legalDocuments;
    late MockCatalogRepository catalogs;
    late MockGuestChoicesStore guestChoices;

    setUp(() {
      legalDocuments = MockLegalDocumentsRepository();
      catalogs = MockCatalogRepository();
      guestChoices = MockGuestChoicesStore();
      when(guestChoices.read)
          .thenAnswer((_) async => const Right(GuestChoices()));
      when(() => legalDocuments.currentDocuments(languageCode: 'kk'))
          .thenAnswer((_) async => Right(currentDocuments));
      when(() => catalogs.cities(languageCode: 'kk'))
          .thenAnswer((_) async => const Right([almaty]));
      when(() => catalogs.categories(languageCode: 'kk'))
          .thenAnswer((_) async => const Right([]));
    });

    test('loads the documents and catalogs in the language', () async {
      final result = await LoadRegistrationDataUseCase(
        legalDocuments,
        catalogs,
        guestChoices,
      )('kk');

      expect(result, Right<Failure, Object>(registrationData()));
    });

    test('brings the choices the user made as a guest (AC11)', () async {
      const chosen = GuestChoices(
        cityId: '2a28dc09-fb56-53ec-ad97-5bca5d84256a',
        interestIds: ['11111111-1111-5111-8111-111111111111'],
      );
      when(guestChoices.read).thenAnswer((_) async => const Right(chosen));

      final result = await LoadRegistrationDataUseCase(
        legalDocuments,
        catalogs,
        guestChoices,
      )('kk');

      expect(
        result.getOrElse(() => throw StateError('failed')).guestChoices,
        chosen,
      );
    });

    test('unreadable guest choices read as none', () async {
      when(guestChoices.read)
          .thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

      final result = await LoadRegistrationDataUseCase(
        legalDocuments,
        catalogs,
        guestChoices,
      )('kk');

      expect(
        result.getOrElse(() => throw StateError('failed')).guestChoices.isEmpty,
        isTrue,
      );
    });

    test('orders the interests by their position', () async {
      const second = CatalogCategory(
        id: '22222222-2222-5222-8222-222222222222',
        slug: 'hiking',
        name: 'Hiking',
        position: 1,
      );
      when(() => catalogs.categories(languageCode: 'kk'))
          .thenAnswer((_) async => const Right([second, volleyball]));

      final result = await LoadRegistrationDataUseCase(
        legalDocuments,
        catalogs,
        guestChoices,
      )('kk');

      expect(result.getOrElse(() => throw StateError('failed')).categories, [
        volleyball,
        second,
      ]);
    });

    test('passes a repository failure on', () async {
      const failure = NoConnectionFailure(source: 'test');
      when(() => catalogs.cities(languageCode: 'kk'))
          .thenAnswer((_) async => const Left(failure));

      final result = await LoadRegistrationDataUseCase(
        legalDocuments,
        catalogs,
        guestChoices,
      )('kk');

      expect(_failure(result), failure);
    });

    test('fails without a current consent document', () async {
      final withoutPrivacy = [
        for (final document in currentDocuments)
          if (document.type != LegalDocumentType.privacyPolicy) document,
      ];
      when(() => legalDocuments.currentDocuments(languageCode: 'kk'))
          .thenAnswer((_) async => Right(withoutPrivacy));

      final result = await LoadRegistrationDataUseCase(
        legalDocuments,
        catalogs,
        guestChoices,
      )('kk');

      expect(_failure(result), isA<InvalidResponseFailure>());
    });

    test('fails without a city', () async {
      when(() => catalogs.cities(languageCode: 'kk'))
          .thenAnswer((_) async => const Right([]));

      final result = await LoadRegistrationDataUseCase(
        legalDocuments,
        catalogs,
        guestChoices,
      )('kk');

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
      DateTime? dateOfBirth,
      String displayName = 'Aigerim',
      List<String> interestIds = const [],
    }) => RegisterUserParams(
      c1Granted: c1Granted,
      c5Granted: c5Granted,
      documents: currentDocuments,
      dateOfBirth: dateOfBirth ?? _exactly18,
      displayName: displayName,
      interestIds: interestIds,
      cityId: almaty.id,
    );

    Future<Either<Failure, String>> register(RegisterUserParams params) =>
        withClock(
          Clock.fixed(_now),
          () => RegisterUserUseCase(repository, tokenHolder)(params),
        );

    RegistrationSubmission sent() =>
        verify(() => repository.register(captureAny())).captured.single
            as RegistrationSubmission;

    test('sends nothing without C1 (A13, AC9)', () async {
      final result = await register(params(c1Granted: false));

      expect(_failure(result), isA<ConsentRequiredFailure>());
      verifyNever(() => repository.register(any()));
    });

    test('C1 only sends the C1 documents, without C5 (AC9, D4)', () async {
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

    test('a ticked C5 adds the marketing consent document (D4)', () async {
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

    test(
      'sends a date under 18 as entered for the backend (A14, D5)',
      () async {
        await register(params(dateOfBirth: _almost18));

        expect(sent().dateOfBirth, _almost18);
      },
    );

    final ending = <String, Failure>{
      'UNDER_MINIMUM_AGE': const UnderMinimumAgeFailure(
        minimumAge: 18,
        source: 'x',
      ),
      'REGISTRATION_BLOCKED': RegistrationBlockedFailure(
        retryAt: DateTime.utc(2026, 12, 27),
        source: 'x',
      ),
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

        final result = await register(params(dateOfBirth: _almost18));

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
      test('a ${name.length}-character name "$name" (R11, A16)', () async {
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

    test('no interests are allowed (A16)', () async {
      final result = await register(params());

      expect(result.isRight(), isTrue);
      expect(sent().interestIds, isEmpty);
    });

    test('sends the token, date, city and distinct interests', () async {
      await register(params(interestIds: [volleyball.id, volleyball.id]));

      final submission = sent();
      expect(submission.registrationToken, 'r' * 32);
      expect(submission.dateOfBirth, _exactly18);
      expect(submission.cityId, almaty.id);
      expect(submission.interestIds, [volleyball.id]);
    });

    test('success clears the redeemed token (D6)', () async {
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

    test('a refused token is cleared (D6)', () async {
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

  group('analytics (BRQ-14 anonymous)', () {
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
      dateOfBirth: _exactly18,
      displayName: 'Aigerim',
      interestIds: [volleyball.id],
      cityId: almaty.id,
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

    test('a failure carries no name, date of birth, token or id', () async {
      when(() => repository.register(any())).thenAnswer(
        (_) async =>
            Left(registrationBackendFailure('DISPLAY_NAME_NOT_ALLOWED')),
      );

      final event = await tracked();

      expect(event.name, 'registration_register_user_usecase_failure');
      final values = '${event.properties}';
      for (final secret in [
        'Aigerim',
        '2008',
        'r' * 32,
        volleyball.id,
        almaty.id,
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
