import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_state.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/load_settings_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_consent_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_feed_personalized_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/settings_fixtures.dart';

class _MockRepo extends Mock implements SettingsRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepo repo;
  late _MockAnalyticsProvider analytics;

  setUpAll(() {
    registerFallbackValue(ConsentKind.location);
    registerFallbackValue(settingsData.location);
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    repo = _MockRepo();
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
  });

  tearDown(() => Analytics.initialize([]));

  test('LoadSettingsUseCase returns the data; a failure is tracked', () async {
    when(() => repo.load()).thenAnswer((_) async => const Right(settingsData));
    expect(
      (await LoadSettingsUseCase(repo)(const NoParams()))
          .toOption()
          .toNullable(),
      settingsData,
    );

    when(
      () => repo.load(),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    expect(
      (await LoadSettingsUseCase(repo)(const NoParams())).isLeft(),
      isTrue,
    );
    verify(() => analytics.track(any())).called(1);
  });

  test('SetFeedPersonalizedUseCase saves the feed mode', () async {
    when(
      () => repo.setFeedPersonalized(personalized: any(named: 'personalized')),
    ).thenAnswer((_) async => const Right(unit));

    final result = await SetFeedPersonalizedUseCase(repo)(false);

    expect(result.isRight(), isTrue);
    verify(() => repo.setFeedPersonalized(personalized: false)).called(1);
  });

  group('SetConsentUseCase', () {
    late SetConsentUseCase useCase;

    setUp(() {
      useCase = SetConsentUseCase(repo);
      when(
        () => repo.recordConsent(
          kind: any(named: 'kind'),
          granted: any(named: 'granted'),
          current: any(named: 'current'),
        ),
      ).thenAnswer(
        (invocation) async => Right(
          (invocation.namedArguments[#current] as ConsentState).copyWith(
            granted: invocation.namedArguments[#granted] as bool,
          ),
        ),
      );
    });

    test('granting records the change with the document versions', () async {
      final result = await useCase(
        SetConsentParams(
          kind: ConsentKind.location,
          granted: true,
          current: settingsData.location,
        ),
      );

      expect(result.toOption().toNullable()?.granted, isTrue);
      verify(
        () => repo.recordConsent(
          kind: ConsentKind.location,
          granted: true,
          current: settingsData.location,
        ),
      ).called(1);
    });

    test('withdrawing marketing records the change (A6)', () async {
      final result = await useCase(
        SetConsentParams(
          kind: ConsentKind.marketing,
          granted: false,
          current: settingsData.marketing,
        ),
      );

      expect(result.toOption().toNullable()?.granted, isFalse);
    });

    test('no change sends nothing', () async {
      final result = await useCase(
        SetConsentParams(
          kind: ConsentKind.marketing,
          granted: true,
          current: settingsData.marketing,
        ),
      );

      expect(result.isRight(), isTrue);
      verifyNever(
        () => repo.recordConsent(
          kind: any(named: 'kind'),
          granted: any(named: 'granted'),
          current: any(named: 'current'),
        ),
      );
    });

    test('a failure is tracked once', () async {
      when(
        () => repo.recordConsent(
          kind: any(named: 'kind'),
          granted: any(named: 'granted'),
          current: any(named: 'current'),
        ),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

      final result = await useCase(
        SetConsentParams(
          kind: ConsentKind.location,
          granted: true,
          current: settingsData.location,
        ),
      );

      expect(result.isLeft(), isTrue);
      verify(() => analytics.track(any())).called(1);
    });
  });
}
