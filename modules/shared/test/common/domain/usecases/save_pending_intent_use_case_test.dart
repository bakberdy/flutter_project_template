import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/common/domain/failures/pending_intent_storage_failure.dart';

class _MockRepository extends Mock implements PendingIntentRepository {}

void main() {
  late _MockRepository repository;

  setUpAll(() => registerFallbackValue(const PendingAction(type: 'fallback')));

  setUp(() => repository = _MockRepository());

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
}
