import 'package:client_auth/src/common/data/repositories/registration_token_repository_impl.dart';
import 'package:client_auth/src/common/domain/repositories/registration_token_repository.dart';
import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/failures/consent_required_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/identity_already_registered_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/update_registration_consents_use_case.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../support/registration_harness.dart';

final _now = DateTime.utc(2026, 11, 27, 5);

Failure? _failure<T>(Either<Failure, T> result) =>
    result.fold((failure) => failure, (_) => null);

void main() {
  setUpAll(RegistrationHarness.setUpAll);

  group('LoadRegistrationDataUseCase', () {
    late MockLegalDocumentsRepository legalDocuments;

    setUp(() {
      legalDocuments = MockLegalDocumentsRepository();
      when(() => legalDocuments.currentConsents(languageCode: 'kk'))
          .thenAnswer((_) async => const Right(currentConsents));
    });

    test('loads the consents in the language', () async {
      final result = await LoadRegistrationDataUseCase(legalDocuments)(
        const LoadRegistrationDataParams(languageCode: 'kk'),
      );

      expect(result, Right<Failure, Object>(registrationData()));
    });

    test('passes a repository failure on', () async {
      const failure = NoConnectionFailure(source: 'test');
      when(() => legalDocuments.currentConsents(languageCode: 'kk'))
          .thenAnswer((_) async => const Left(failure));

      final result = await LoadRegistrationDataUseCase(legalDocuments)(
        const LoadRegistrationDataParams(languageCode: 'kk'),
      );

      expect(_failure(result), failure);
    });
  });

  test(
    'a load keeps the ticked consents the documents still ask for',
    () async {
      final legalDocuments = MockLegalDocumentsRepository();
      when(() => legalDocuments.currentConsents(languageCode: 'kk'))
          .thenAnswer((_) async => const Right(currentConsents));

      final result = await LoadRegistrationDataUseCase(legalDocuments)(
        const LoadRegistrationDataParams(
          languageCode: 'kk',
          grantedIds: {'terms', 'gone'},
        ),
      );

      expect(result.getOrElse(() => throw StateError('failed')).grantedIds, {
        'terms',
      });
    },
  );

  group('UpdateRegistrationConsentsUseCase', () {
    final update = UpdateRegistrationConsentsUseCase();

    Future<RegistrationData> updated(
      RegistrationData data,
      String id, {
      required bool granted,
    }) async {
      final result = await update(
        UpdateRegistrationConsentsParams(data: data, id: id, granted: granted),
      );
      return result.getOrElse(() => throw StateError('failed'));
    }

    test('ticks and unticks a consent', () async {
      final ticked = await updated(registrationData(), 'terms', granted: true);
      expect(ticked.grantedIds, {'terms'});
      expect(ticked.requiredGranted, isFalse);

      final both = await updated(ticked, 'privacy', granted: true);
      expect(both.requiredGranted, isTrue);

      final unticked = await updated(both, 'terms', granted: false);
      expect(unticked.grantedIds, {'privacy'});
    });

    test('an id the documents do not ask for changes nothing', () async {
      expect(
        await updated(registrationData(), 'gone', granted: true),
        registrationData(),
      );
    });
  });

  group('RegisterUserUseCase', () {
    late MockRegistrationRepository repository;
    late RegistrationTokenRepository registrationTokens;

    setUp(() {
      repository = MockRegistrationRepository();
      registrationTokens = RegistrationTokenRepositoryImpl()
        ..hold(registrationToken(_now));
      when(() => repository.register(any()))
          .thenAnswer((_) async => const Right('user-1'));
    });

    RegisterUserParams params({
      Set<String> grantedIds = const {'terms', 'privacy'},
      String displayName = 'Aigerim',
    }) => RegisterUserParams(
      consents: currentConsents,
      grantedIds: grantedIds,
      displayName: displayName,
    );

    Future<Either<Failure, String>> register(RegisterUserParams params) =>
        withClock(
          Clock.fixed(_now),
          () => RegisterUserUseCase(repository, registrationTokens)(params),
        );

    RegistrationSubmission sent() =>
        verify(() => repository.register(captureAny())).captured.single
            as RegistrationSubmission;

    test('sends nothing while a required consent is missing', () async {
      final result = await register(params(grantedIds: const {'terms'}));

      expect(_failure(result), isA<ConsentRequiredFailure>());
      verifyNever(() => repository.register(any()));
    });

    test('the required consents alone send only those', () async {
      await register(params());

      expect(
        [for (final consent in sent().consents) consent.id],
        ['terms', 'privacy'],
      );
    });

    test('a ticked optional consent is sent with its version', () async {
      await register(params(grantedIds: const {'terms', 'privacy', 'news'}));

      final consents = sent().consents;
      expect([for (final c in consents) c.id], ['terms', 'privacy', 'news']);
      expect(consents.every((consent) => consent.version == '1.0'), isTrue);
    });

    test('an unknown granted id is not sent', () async {
      await register(params(grantedIds: const {'terms', 'privacy', 'other'}));

      expect([for (final c in sent().consents) c.id], ['terms', 'privacy']);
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
        expect(registrationTokens.current, isNull);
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
      expect(registrationTokens.current, isNull);
    });

    test('sends nothing without a held token', () async {
      registrationTokens.clear();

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
      expect(registrationTokens.current, isNull);
    });

    test('another refusal keeps the token for a retry', () async {
      when(() => repository.register(any())).thenAnswer(
        (_) async => const Left(DisplayNameNotAllowedFailure(source: 'x')),
      );

      final result = await register(params());

      expect(_failure(result), isA<DisplayNameNotAllowedFailure>());
      expect(
        withClock(Clock.fixed(_now), () => registrationTokens.current),
        isNotNull,
      );
    });
  });

  group('analytics', () {
    late _MockAnalyticsProvider analytics;
    late MockRegistrationRepository repository;
    late RegistrationTokenRepository registrationTokens;

    setUpAll(() {
      registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    });

    setUp(() {
      analytics = _MockAnalyticsProvider();
      when(() => analytics.track(any())).thenAnswer((_) async {});
      Analytics.initialize([analytics]);
      repository = MockRegistrationRepository();
      registrationTokens = RegistrationTokenRepositoryImpl()
        ..hold(registrationToken(_now));
    });

    tearDown(() => Analytics.initialize([]));

    const params = RegisterUserParams(
      consents: currentConsents,
      grantedIds: {'terms', 'privacy', 'news'},
      displayName: 'Aigerim',
    );

    Future<AnalyticsEvent> tracked() async {
      await withClock(
        Clock.fixed(_now),
        () => RegisterUserUseCase(repository, registrationTokens)(params),
      );
      await pumpEventQueue();
      return verify(() => analytics.track(captureAny())).captured.single
          as AnalyticsEvent;
    }

    test('success carries only the number of granted consents', () async {
      when(() => repository.register(any()))
          .thenAnswer((_) async => const Right('user-1'));

      final event = await tracked();

      expect(event.name, 'registration_register_user_usecase_success');
      expect(event.properties, const {'granted_count': 3});
    });

    test('a failure carries no name, token or id', () async {
      when(() => repository.register(any())).thenAnswer(
        (_) async =>
            Left(registrationBackendFailure('DISPLAY_NAME_NOT_ALLOWED')),
      );

      final event = await tracked();

      expect(event.name, 'registration_register_user_usecase_failure');
      final values = '${event.properties}';
      for (final secret in ['Aigerim', 'r' * 32, 'user-1']) {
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
