import 'dart:async';

import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update_check.dart';
import 'package:client_auth/src/features/app_update/domain/failures/app_store_unavailable_failure.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/dismiss_app_update_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/load_app_update_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/open_store_use_case.dart';
import 'package:client_auth/src/features/app_update/presentation/blocs/app_update/app_update_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoad extends Mock implements LoadAppUpdateUseCase {}

class _MockDismiss extends Mock implements DismissAppUpdateUseCase {}

class _MockOpenStore extends Mock implements OpenStoreUseCase {}

const _optional = AppUpdate.optional(
  latestVersion: '1.4.0',
  storeUrl: 'https://store.example/app',
);
const _mandatory = AppUpdate.mandatory(storeUrl: 'https://store.example/app');

void main() {
  setUpAll(() {
    registerFallbackValue((
      check: const AppUpdateCheck(),
      dismissedVersion: null,
    ));
    registerFallbackValue(const AppUpdate.none());
  });

  late _MockLoad load;
  late _MockDismiss dismiss;
  late _MockOpenStore openStore;
  late AppUpdateBloc bloc;

  setUp(() {
    load = _MockLoad();
    dismiss = _MockDismiss();
    openStore = _MockOpenStore();
    when(
      () => dismiss(any()),
    ).thenAnswer(
      (_) async => const Right((update: AppUpdate.none(), version: '1.4.0')),
    );
    when(() => openStore(any())).thenAnswer((_) async => const Right(unit));
    bloc = AppUpdateBloc(load, dismiss, openStore);
    addTearDown(bloc.close);
  });

  final checked = AppUpdateCheck(fetchedAt: DateTime.utc(2026, 11, 28));
  final failed = AppUpdateCheck(failedAt: DateTime.utc(2026, 11, 28));

  void answer(AppUpdate update) => when(
    () => load(any()),
  ).thenAnswer((_) async => Right((check: checked, update: update)));

  void noAnswer() => when(
    () => load(any()),
  ).thenAnswer((_) async => Right((check: failed, update: null)));

  Future<void> add(AppUpdateEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  test('starts with nothing to show', () {
    expect(bloc.state, const AppUpdateState());
  });

  test('up to date stays empty', () async {
    answer(const AppUpdate.none());

    await add(const AppUpdateEvent.started());

    expect(bloc.state.update, const AppUpdate.none());
  });

  test('an optional update shows the banner', () async {
    answer(_optional);

    await add(const AppUpdateEvent.started());

    expect(bloc.state.update, _optional);
  });

  test('a mandatory update blocks', () async {
    answer(_mandatory);

    await add(const AppUpdateEvent.started());

    expect(bloc.state.update, _mandatory);
  });

  test('a failed check shows nothing and keeps what is shown', () async {
    noAnswer();
    await add(const AppUpdateEvent.started());
    expect(bloc.state, AppUpdateState(check: failed));

    answer(_mandatory);
    await add(const AppUpdateEvent.resumed());
    noAnswer();
    await add(const AppUpdateEvent.resumed());

    expect(bloc.state.update, _mandatory);
  });

  test('each check gets what the last one learned and the dismissed '
      'version', () async {
    answer(_optional);
    await add(const AppUpdateEvent.started());
    await add(const AppUpdateEvent.dismissed());
    answer(const AppUpdate.none());
    await add(const AppUpdateEvent.resumed());

    expect(verify(() => load(captureAny())).captured, [
      (check: const AppUpdateCheck(), dismissedVersion: null),
      (check: checked, dismissedVersion: '1.4.0'),
    ]);
    expect(bloc.state.dismissedVersion, '1.4.0');
  });

  test('resuming reads again and an update fixed by the store clears the '
      'blocking state', () async {
    answer(_mandatory);
    await add(const AppUpdateEvent.started());

    answer(const AppUpdate.none());
    await add(const AppUpdateEvent.resumed());

    expect(bloc.state.update, const AppUpdate.none());
    verify(() => load(any())).called(2);
  });

  test('dismissing shows the notice the use case leaves', () async {
    answer(_optional);
    await add(const AppUpdateEvent.started());

    await add(const AppUpdateEvent.dismissed());

    expect(bloc.state.update, const AppUpdate.none());
    verify(() => dismiss(_optional)).called(1);
  });

  test('a notice the use case keeps keeps "Try again"', () async {
    when(
      () => dismiss(any()),
    ).thenAnswer(
      (_) async => const Right((update: _mandatory, version: null)),
    );
    when(() => openStore(any())).thenAnswer(
      (_) async => const Left(AppStoreUnavailableFailure(source: 'test')),
    );
    answer(_mandatory);
    await add(const AppUpdateEvent.started());
    await add(const AppUpdateEvent.openStoreRequested());

    await add(const AppUpdateEvent.dismissed());

    expect(
      bloc.state,
      AppUpdateState(update: _mandatory, check: checked, storeFailed: true),
    );
  });

  test('opens the store of a mandatory update', () async {
    answer(_mandatory);
    await add(const AppUpdateEvent.started());

    await add(const AppUpdateEvent.openStoreRequested());

    verify(() => openStore(_mandatory)).called(1);
    expect(bloc.state, AppUpdateState(update: _mandatory, check: checked));
  });

  test('a store that cannot open keeps the state and offers "Try again" '
      '', () async {
    when(() => openStore(any())).thenAnswer(
      (_) async => const Left(AppStoreUnavailableFailure(source: 'test')),
    );
    answer(_mandatory);
    await add(const AppUpdateEvent.started());

    await add(const AppUpdateEvent.openStoreRequested());
    expect(
      bloc.state,
      AppUpdateState(update: _mandatory, check: checked, storeFailed: true),
    );

    // The same answer on a later check keeps "Try again"; trying again
    // that works clears it.
    await add(const AppUpdateEvent.resumed());
    expect(bloc.state.storeFailed, isTrue);
    when(() => openStore(any())).thenAnswer((_) async => const Right(unit));
    await add(const AppUpdateEvent.openStoreRequested());
    expect(bloc.state.storeFailed, isFalse);
  });

  test('Update loads while the store page opens', () async {
    answer(_mandatory);
    await add(const AppUpdateEvent.started());
    final slow = Completer<Either<Failure, Unit>>();
    when(() => openStore(any())).thenAnswer((_) => slow.future);

    await add(const AppUpdateEvent.openStoreRequested());
    expect(bloc.state.updateButton, ButtonStatus.loading);

    slow.complete(const Right(unit));
    await pumpEventQueue();
    expect(bloc.state.updateButton, ButtonStatus.enabled);
  });

  test(
    'a dismissal during a check in flight is not undone by it',
    () async {
      answer(_optional);
      await add(const AppUpdateEvent.started());
      final slow = Completer<Either<Failure, AppUpdateAnswer>>();
      when(() => load(any())).thenAnswer((_) => slow.future);

      bloc
        ..add(const AppUpdateEvent.resumed())
        ..add(const AppUpdateEvent.dismissed());
      await pumpEventQueue();
      slow.complete(Right((check: checked, update: _optional)));
      await pumpEventQueue();

      expect(bloc.state.update, const AppUpdate.none());
      verify(() => dismiss(_optional)).called(1);
    },
  );

  test('a double tap on Update opens the store once', () async {
    answer(_mandatory);
    await add(const AppUpdateEvent.started());
    final slow = Completer<Either<Failure, Unit>>();
    when(() => openStore(any())).thenAnswer((_) => slow.future);

    bloc
      ..add(const AppUpdateEvent.openStoreRequested())
      ..add(const AppUpdateEvent.openStoreRequested());
    await pumpEventQueue();
    slow.complete(const Right(unit));
    await pumpEventQueue();

    verify(() => openStore(any())).called(1);
  });

  test('a store failure never lands on a notice that has cleared', () async {
    answer(_mandatory);
    await add(const AppUpdateEvent.started());
    final slow = Completer<Either<Failure, Unit>>();
    when(() => openStore(any())).thenAnswer((_) => slow.future);

    bloc.add(const AppUpdateEvent.openStoreRequested());
    await pumpEventQueue();
    answer(const AppUpdate.none());
    await add(const AppUpdateEvent.resumed());
    slow.complete(const Left(AppStoreUnavailableFailure(source: 'test')));
    await pumpEventQueue();

    expect(bloc.state, AppUpdateState(check: checked));
  });
}
