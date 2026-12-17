import 'dart:async';

import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_state.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/settings_data.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/load_settings_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_consent_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_feed_personalized_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/settings/settings_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/settings_fixtures.dart';

class _MockLoad extends Mock implements LoadSettingsUseCase {}

class _MockFeed extends Mock implements SetFeedPersonalizedUseCase {}

class _MockConsent extends Mock implements SetConsentUseCase {}

void main() {
  late _MockLoad load;
  late _MockFeed feed;
  late _MockConsent consent;
  late SettingsBloc bloc;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      SetConsentParams(
        kind: ConsentKind.location,
        granted: true,
        current: settingsData.location,
      ),
    );
  });

  setUp(() {
    load = _MockLoad();
    feed = _MockFeed();
    consent = _MockConsent();
    when(() => load(any())).thenAnswer((_) async => const Right(settingsData));
    bloc = SettingsBloc(load, feed, consent);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> opened() async {
    bloc.add(const SettingsEvent.started());
    await settle();
  }

  test('started loads the settings', () async {
    await opened();

    expect(bloc.state.data, settingsData);
  });

  test('a failed load shows the error; started again retries', () async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await opened();
    expect(bloc.state.loadStatus, isA<ErrorStateStatus>());

    when(() => load(any())).thenAnswer((_) async => const Right(settingsData));
    await opened();
    expect(bloc.state.data, settingsData);
  });

  test('a retry keeps the failure while it loads; success clears it', () async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await opened();

    final pending = Completer<Either<Failure, SettingsData>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    await opened();
    expect(bloc.state.loadStatus.isLoading, isTrue);
    expect(bloc.state.loadFailure, isA<NoConnectionFailure>());

    pending.complete(const Right(settingsData));
    await settle();
    expect(bloc.state.loadFailure, isNull);
  });

  test('the feed switch is saved and shown', () async {
    when(() => feed(any())).thenAnswer((_) async => const Right(unit));
    await opened();

    bloc.add(const SettingsEvent.feedChanged(personalized: false));
    await settle();

    expect(bloc.state.data?.feedPersonalized, isFalse);
    expect(bloc.state.saving, isEmpty);
    verify(() => feed(false)).called(1);
  });

  test('a feed change that fails keeps the value and tells why', () async {
    when(() => feed(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await opened();

    bloc.add(const SettingsEvent.feedChanged(personalized: false));
    await settle();

    expect(bloc.state.data?.feedPersonalized, isTrue);
    expect(bloc.state.saveFailure, isNotNull);
    expect(bloc.state.failureSerial, 1);
  });

  test('both consents are recorded and shown', () async {
    when(() => consent(any())).thenAnswer((invocation) async {
      final params = invocation.positionalArguments.first as SetConsentParams;
      return Right(params.current.copyWith(granted: params.granted));
    });
    await opened();

    bloc
      ..add(
        const SettingsEvent.consentChanged(
          kind: ConsentKind.location,
          granted: true,
        ),
      )
      ..add(
        const SettingsEvent.consentChanged(
          kind: ConsentKind.marketing,
          granted: false,
        ),
      );
    await settle();
    await settle();

    expect(bloc.state.data?.location.granted, isTrue);
    expect(bloc.state.data?.marketing.granted, isFalse);
  });

  test('a failed consent keeps the old state', () async {
    when(() => consent(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await opened();

    bloc.add(
      const SettingsEvent.consentChanged(
        kind: ConsentKind.location,
        granted: true,
      ),
    );
    await settle();

    expect(bloc.state.data?.location.granted, isFalse);
    expect(bloc.state.failureSerial, 1);
  });

  test('a second tap on the same checkbox while it saves is dropped', () async {
    when(() => consent(any())).thenAnswer((invocation) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final params = invocation.positionalArguments.first as SetConsentParams;
      return Right(ConsentState(granted: params.granted, documents: const []));
    });
    await opened();

    bloc
      ..add(
        const SettingsEvent.consentChanged(
          kind: ConsentKind.location,
          granted: true,
        ),
      )
      ..add(
        const SettingsEvent.consentChanged(
          kind: ConsentKind.location,
          granted: false,
        ),
      );
    await Future<void>.delayed(const Duration(milliseconds: 60));

    verify(() => consent(any())).called(1);
  });
}
