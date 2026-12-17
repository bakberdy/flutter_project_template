import 'dart:async';

import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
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
  setUpAll(() => registerFallbackValue(const NoParams()));

  late _MockLoad load;
  late _MockDismiss dismiss;
  late _MockOpenStore openStore;
  late AppUpdateBloc bloc;

  setUp(() {
    load = _MockLoad();
    dismiss = _MockDismiss();
    openStore = _MockOpenStore();
    when(() => dismiss(any())).thenAnswer((_) async => const Right(unit));
    when(() => openStore(any())).thenAnswer((_) async => const Right(unit));
    bloc = AppUpdateBloc(load, dismiss, openStore);
    addTearDown(bloc.close);
  });

  void answer(AppUpdate update) =>
      when(() => load(any())).thenAnswer((_) async => Right(update));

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

  test('an optional update shows the banner (AC16)', () async {
    answer(_optional);

    await add(const AppUpdateEvent.started());

    expect(bloc.state.update, _optional);
  });

  test('a mandatory update blocks (AC17)', () async {
    answer(_mandatory);

    await add(const AppUpdateEvent.started());

    expect(bloc.state.update, _mandatory);
  });

  test('a failed check shows nothing and keeps what is shown', () async {
    when(
      () => load(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 'test')));
    await add(const AppUpdateEvent.started());
    expect(bloc.state, const AppUpdateState());

    answer(_mandatory);
    await add(const AppUpdateEvent.resumed());
    when(
      () => load(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 'test')));
    await add(const AppUpdateEvent.resumed());

    expect(bloc.state.update, _mandatory);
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

  test('dismissing hides the banner and stores the version (A23)', () async {
    answer(_optional);
    await add(const AppUpdateEvent.started());

    await add(const AppUpdateEvent.dismissed());

    expect(bloc.state.update, const AppUpdate.none());
    verify(() => dismiss('1.4.0')).called(1);
  });

  test('a dismissal that cannot be stored still hides the banner', () async {
    when(
      () => dismiss(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 'test')));
    answer(_optional);
    await add(const AppUpdateEvent.started());

    await add(const AppUpdateEvent.dismissed());

    expect(bloc.state.update, const AppUpdate.none());
  });

  test('dismissing without a banner does nothing', () async {
    await add(const AppUpdateEvent.dismissed());

    verifyNever(() => dismiss(any()));
  });

  test('opens the store of a mandatory update', () async {
    answer(_mandatory);
    await add(const AppUpdateEvent.started());

    await add(const AppUpdateEvent.openStoreRequested());

    verify(() => openStore('https://store.example/app')).called(1);
    expect(bloc.state, const AppUpdateState(update: _mandatory));
  });

  test('a store that cannot open keeps the state and offers "Try again" '
      '(A24)', () async {
    when(() => openStore(any())).thenAnswer(
      (_) async => const Left(AppStoreUnavailableFailure(source: 'test')),
    );
    answer(_mandatory);
    await add(const AppUpdateEvent.started());

    await add(const AppUpdateEvent.openStoreRequested());
    expect(
      bloc.state,
      const AppUpdateState(update: _mandatory, storeFailed: true),
    );

    // The same answer on a later check keeps "Try again"; trying again
    // that works clears it.
    await add(const AppUpdateEvent.resumed());
    expect(bloc.state.storeFailed, isTrue);
    when(() => openStore(any())).thenAnswer((_) async => const Right(unit));
    await add(const AppUpdateEvent.openStoreRequested());
    expect(bloc.state.storeFailed, isFalse);
  });

  test('a null store URL is passed on and fails', () async {
    when(() => openStore(any())).thenAnswer(
      (_) async => const Left(AppStoreUnavailableFailure(source: 'test')),
    );
    answer(const AppUpdate.mandatory(storeUrl: null));
    await add(const AppUpdateEvent.started());

    await add(const AppUpdateEvent.openStoreRequested());

    verify(() => openStore(null)).called(1);
    expect(bloc.state.storeFailed, isTrue);
  });

  test('opening the store with nothing to update does nothing', () async {
    await add(const AppUpdateEvent.openStoreRequested());

    verifyNever(() => openStore(any()));
  });

  test(
    'a dismissal during a check in flight is not undone by it (A23)',
    () async {
      answer(_optional);
      await add(const AppUpdateEvent.started());
      final slow = Completer<Either<Failure, AppUpdate>>();
      when(() => load(any())).thenAnswer((_) => slow.future);

      bloc
        ..add(const AppUpdateEvent.resumed())
        ..add(const AppUpdateEvent.dismissed());
      await pumpEventQueue();
      slow.complete(const Right(_optional));
      await pumpEventQueue();

      expect(bloc.state.update, const AppUpdate.none());
      verify(() => dismiss('1.4.0')).called(1);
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

    expect(bloc.state, const AppUpdateState());
  });
}
