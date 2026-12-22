import 'dart:async';

import 'package:client_preferences/src/common/domain/entities/consent.dart';
import 'package:client_preferences/src/features/app_language/domain/usecases/watch_user_language_use_case.dart';
import 'package:client_preferences/src/features/consents/domain/entities/consent_choices.dart';
import 'package:client_preferences/src/features/consents/domain/usecases/load_consents_use_case.dart';
import 'package:client_preferences/src/features/consents/domain/usecases/set_consent_use_case.dart';
import 'package:client_preferences/src/features/settings/presentation/blocs/settings/settings_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoad extends Mock implements LoadConsentsUseCase {}

class _MockSet extends Mock implements SetConsentUseCase {}

class _MockWatch extends Mock implements WatchUserLanguageUseCase {}

const _consent = Consent(
  code: 'diagnostics',
  version: '1',
  title: 'Diagnostics',
  description: '',
  granted: false,
);

void main() {
  late _MockLoad load;
  late _MockSet set;
  late SettingsBloc bloc;

  setUpAll(
    () => registerFallbackValue(
      const SetConsentParams(
        consents: [],
        code: '',
        granted: false,
        languageCode: '',
      ),
    ),
  );

  setUp(() {
    load = _MockLoad();
    set = _MockSet();
    final watch = _MockWatch();
    when(watch.disconnect).thenAnswer((_) async {});
    bloc = SettingsBloc(load, set, watch);
  });

  tearDown(() => bloc.close());

  test('Retry loads with the failure on screen', () async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 'test')),
    );
    bloc.add(const SettingsEvent.started(languageCode: 'en'));
    await bloc.stream.firstWhere((s) => s.loadStatus.isError);

    final pending = Completer<Either<Failure, ConsentChoices>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    bloc.add(const SettingsEvent.retried(languageCode: 'en'));
    await pumpEventQueue();
    expect(bloc.state.retryButton, ButtonStatus.loading);
    expect(bloc.state.loadStatus.isError, isTrue);

    pending.complete(Right(ConsentChoices.of(const [_consent])));
    await bloc.stream.firstWhere((s) => s.loadStatus.isSuccess);
    expect(bloc.state.retryButton, ButtonStatus.enabled);
    expect(bloc.state.consents, [_consent]);
  });

  test('a Retry that fails again gives the button back', () async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 'test')),
    );
    bloc.add(const SettingsEvent.started(languageCode: 'en'));
    await bloc.stream.firstWhere((s) => s.loadStatus.isError);

    final pending = Completer<Either<Failure, ConsentChoices>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    bloc.add(const SettingsEvent.retried(languageCode: 'en'));
    await bloc.stream.firstWhere((s) => s.retryButton.isLoading);

    pending.complete(const Left(NoConnectionFailure(source: 'test')));
    await bloc.stream.firstWhere((s) => !s.retryButton.isLoading);
    expect(bloc.state.retryButton, ButtonStatus.enabled);
    expect(bloc.state.loadStatus.isError, isTrue);
  });

  test('a change shows the list the use case returns', () async {
    when(() => load(any()))
        .thenAnswer((_) async => Right(ConsentChoices.of(const [_consent])));
    const granted = Consent(
      code: 'diagnostics',
      version: '1',
      title: 'Diagnostics',
      description: '',
      granted: true,
    );
    when(() => set(any()))
        .thenAnswer((_) async => Right(ConsentChoices.of(const [granted])));
    bloc.add(const SettingsEvent.started(languageCode: 'en'));
    await bloc.stream.firstWhere((s) => s.loadStatus.isSuccess);

    expect(bloc.state.consentButtons, {'diagnostics': ButtonStatus.enabled});

    bloc.add(
      const SettingsEvent.consentChanged(
        code: 'diagnostics',
        granted: true,
        languageCode: 'en',
      ),
    );
    await bloc.stream.firstWhere(
      (s) => s.consentButtons['diagnostics'] == ButtonStatus.loading,
    );
    await bloc.stream.firstWhere(
      (s) => s.consentButtons['diagnostics'] != ButtonStatus.loading,
    );

    expect(bloc.state.consents, [granted]);
    expect(bloc.state.consentButtons, {'diagnostics': ButtonStatus.enabled});
  });

  test('a consent that cannot be withdrawn takes no change', () async {
    const locked = Consent(
      code: 'terms',
      version: '1',
      title: 'Terms',
      description: '',
      granted: true,
      withdrawable: false,
    );
    when(() => load(any()))
        .thenAnswer((_) async => Right(ConsentChoices.of(const [locked])));
    bloc.add(const SettingsEvent.started(languageCode: 'en'));
    await bloc.stream.firstWhere((s) => s.loadStatus.isSuccess);

    expect(bloc.state.consentButtons, {'terms': ButtonStatus.disabled});
    bloc.add(
      const SettingsEvent.consentChanged(
        code: 'terms',
        granted: false,
        languageCode: 'en',
      ),
    );
    await pumpEventQueue();
    verifyNever(() => set(any()));
  });

  test(
    'a failed change shows the failure and the checkbox works again',
    () async {
      when(() => load(any()))
          .thenAnswer((_) async => Right(ConsentChoices.of(const [_consent])));
      when(() => set(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      bloc.add(const SettingsEvent.started(languageCode: 'en'));
      await bloc.stream.firstWhere((s) => s.loadStatus.isSuccess);

      bloc.add(
        const SettingsEvent.consentChanged(
          code: 'diagnostics',
          granted: true,
          languageCode: 'en',
        ),
      );
      await bloc.stream.firstWhere((s) => s.failureSerial == 1);

      expect(bloc.state.saveFailure, isA<NoConnectionFailure>());
      expect(bloc.state.consents, [_consent]);
      expect(bloc.state.consentButtons, {'diagnostics': ButtonStatus.enabled});
    },
  );
}
