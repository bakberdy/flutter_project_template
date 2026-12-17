import 'package:client_auth/src/features/pending_intent/domain/entities/pending_resolution.dart';
import 'package:client_auth/src/features/pending_intent/domain/failures/pending_intent_storage_failure.dart';
import 'package:client_auth/src/features/pending_intent/domain/usecases/clear_pending_intent_use_case.dart';
import 'package:client_auth/src/features/pending_intent/domain/usecases/resolve_pending_intent_use_case.dart';
import 'package:client_auth/src/features/pending_intent/domain/usecases/save_pending_intent_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockStore extends Mock implements PendingIntentStore {}

PendingActionHandler _handler() =>
    PendingActionHandler(label: (_) => 'label', run: (_, _) async {});

void main() {
  late _MockStore store;
  late PendingActionRegistry handlers;

  setUpAll(() => registerFallbackValue(const PendingAction(type: 'fallback')));

  setUp(() {
    store = _MockStore();
    handlers = PendingActionRegistry();
  });

  group('SavePendingIntentUseCase', () {
    test('stores the intent', () async {
      when(() => store.save(any())).thenAnswer((_) async => const Right(unit));
      const intent = PendingAction(type: 'create_event');

      final result = await SavePendingIntentUseCase(store)(intent);

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => store.save(intent)).called(1);
    });

    test('a failing store is a failure', () async {
      when(() => store.save(any())).thenAnswer(
        (_) async => const Left(PendingIntentStorageFailure(source: 'store')),
      );

      final result = await SavePendingIntentUseCase(store)(
        const PendingDestination.tab(ClientMainTab.profile),
      );

      expect(result.isLeft(), isTrue);
    });
  });

  group('ClearPendingIntentUseCase', () {
    test('clears the store', () async {
      when(() => store.clear()).thenAnswer((_) async => const Right(unit));

      final result = await ClearPendingIntentUseCase(store)(const NoParams());

      expect(result.isRight(), isTrue);
      verify(() => store.clear()).called(1);
    });

    test('a failing store is a failure', () async {
      when(() => store.clear()).thenAnswer(
        (_) async => const Left(PendingIntentStorageFailure(source: 'store')),
      );

      final result = await ClearPendingIntentUseCase(store)(const NoParams());

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<PendingIntentStorageFailure>(),
      );
    });
  });

  group('ResolvePendingIntentUseCase', () {
    User user({UserStatus status = UserStatus.active}) => User(
      id: 'user-1',
      email: 'user@example.com',
      role: UserRole.user,
      status: status,
      isVerified: true,
      createdAt: DateTime.utc(2026),
    );

    Future<PendingResolution?> resolve([User? forUser]) async {
      final result = await ResolvePendingIntentUseCase(store)(
        ResolvePendingIntentParams(user: forUser ?? user(), handlers: handlers),
      );
      return result.fold((_) => null, (resolution) => resolution);
    }

    for (final status in [
      UserStatus.suspended,
      UserStatus.banned,
      UserStatus.deletionRequested,
    ]) {
      test(
        'a $status user resumes nothing and the intent is dropped',
        () async {
          when(() => store.clear()).thenAnswer((_) async => const Right(unit));

          expect(
            await resolve(user(status: status)),
            const NoPendingResolution(),
          );

          verify(() => store.clear()).called(1);
          verifyNever(() => store.take());
        },
      );
    }

    test('nothing pending resolves to nothing', () async {
      when(() => store.take()).thenAnswer((_) async => const Right(null));

      expect(await resolve(), const NoPendingResolution());
    });

    test('a tab destination opens without a prompt', () async {
      when(() => store.take()).thenAnswer(
        (_) async =>
            const Right(PendingDestination.tab(ClientMainTab.myEvents)),
      );

      expect(
        await resolve(),
        const OpenPendingDestination(
          PendingDestination.tab(ClientMainTab.myEvents),
        ),
      );
    });

    test('a profile destination opens without a prompt', () async {
      when(() => store.take()).thenAnswer(
        (_) async => const Right(PendingDestination.profile('user-9')),
      );

      expect(
        await resolve(),
        const OpenPendingDestination(PendingDestination.profile('user-9')),
      );
    });

    test('an action with a handler needs a confirmation', () async {
      handlers.register('create_event', _handler());
      when(() => store.take()).thenAnswer(
        (_) async => const Right(PendingAction(type: 'create_event')),
      );

      expect(
        await resolve(),
        const ConfirmPendingAction(PendingAction(type: 'create_event')),
      );
    });

    test('an action without a handler is dropped', () async {
      when(() => store.take()).thenAnswer(
        (_) async =>
            const Right(PendingAction(type: 'join_event', eventId: 'e-1')),
      );

      expect(await resolve(), const NoPendingResolution());
    });

    test('the intent is taken once, so it cannot resolve twice', () async {
      when(() => store.take()).thenAnswer((_) async => const Right(null));

      await resolve();

      verify(() => store.take()).called(1);
      verifyNever(() => store.peek());
    });

    test('a failing store is a failure', () async {
      when(() => store.take()).thenAnswer(
        (_) async => const Left(PendingIntentStorageFailure(source: 'store')),
      );

      expect(await resolve(), isNull);
    });
  });
}
