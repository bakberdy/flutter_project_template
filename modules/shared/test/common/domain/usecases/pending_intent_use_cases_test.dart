import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/common/domain/entities/pending_resolution.dart';
import 'package:shared/src/common/domain/failures/pending_intent_storage_failure.dart';
import 'package:shared/src/common/domain/usecases/resolve_pending_intent_use_case.dart';

class _MockRepository extends Mock implements PendingIntentRepository {}

void main() {
  late _MockRepository repository;
  var actionTypes = <String>{};

  setUpAll(() => registerFallbackValue(const PendingAction(type: 'fallback')));

  setUp(() {
    repository = _MockRepository();
    actionTypes = {};
  });

  group('SavePendingIntentUseCase', () {
    test('saves the intent', () async {
      when(() => repository.save(any()))
          .thenAnswer((_) async => const Right(unit));
      const intent = PendingAction(type: 'compose');

      final result = await SavePendingIntentUseCase(repository)(intent);

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => repository.save(intent)).called(1);
    });

    test('a failing repository is a failure', () async {
      when(() => repository.save(any())).thenAnswer(
        (_) async =>
            const Left(PendingIntentStorageFailure(source: 'repository')),
      );

      final result = await SavePendingIntentUseCase(repository)(
        const PendingDestination.tab(ClientMainTab.profile),
      );

      expect(result.isLeft(), isTrue);
    });
  });

  group('ClearPendingIntentUseCase', () {
    test('clears the repository', () async {
      when(() => repository.clear()).thenAnswer((_) async => const Right(unit));

      final result = await ClearPendingIntentUseCase(repository)(
        const NoParams(),
      );

      expect(result.isRight(), isTrue);
      verify(() => repository.clear()).called(1);
    });

    test('a failing repository is a failure', () async {
      when(() => repository.clear()).thenAnswer(
        (_) async =>
            const Left(PendingIntentStorageFailure(source: 'repository')),
      );

      final result = await ClearPendingIntentUseCase(repository)(
        const NoParams(),
      );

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
      status: status,
      isVerified: true,
      createdAt: DateTime.utc(2026),
    );

    Future<PendingResolution?> resolve([User? forUser]) async {
      final result = await ResolvePendingIntentUseCase(repository)(
        ResolvePendingIntentParams(
          user: forUser ?? user(),
          actionTypes: actionTypes,
        ),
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
          when(() => repository.clear())
              .thenAnswer((_) async => const Right(unit));

          expect(
            await resolve(user(status: status)),
            const NoPendingResolution(),
          );

          verify(() => repository.clear()).called(1);
          verifyNever(() => repository.take());
        },
      );
    }

    test('nothing pending resolves to nothing', () async {
      when(() => repository.take()).thenAnswer((_) async => const Right(null));

      expect(await resolve(), const NoPendingResolution());
    });

    test('a tab destination opens without a prompt', () async {
      when(() => repository.take()).thenAnswer(
        (_) async => const Right(PendingDestination.tab(ClientMainTab.home)),
      );

      expect(
        await resolve(),
        const OpenPendingDestination(
          PendingDestination.tab(ClientMainTab.home),
        ),
      );
    });

    test('an action of a known type needs a confirmation', () async {
      actionTypes = {'compose'};
      when(() => repository.take()).thenAnswer(
        (_) async => const Right(PendingAction(type: 'compose')),
      );

      expect(
        await resolve(),
        const ConfirmPendingAction(PendingAction(type: 'compose')),
      );
    });

    test('an action of an unknown type is dropped', () async {
      when(() => repository.take()).thenAnswer(
        (_) async =>
            const Right(PendingAction(type: 'open_item', argument: 'i-1')),
      );

      expect(await resolve(), const NoPendingResolution());
    });

    test('the intent is taken once, so it cannot resolve twice', () async {
      when(() => repository.take()).thenAnswer((_) async => const Right(null));

      await resolve();

      verify(() => repository.take()).called(1);
      verifyNever(() => repository.peek());
    });

    test('a failing repository is a failure', () async {
      when(() => repository.take()).thenAnswer(
        (_) async =>
            const Left(PendingIntentStorageFailure(source: 'repository')),
      );

      expect(await resolve(), isNull);
    });
  });
}
