import 'dart:async';

import 'package:client_profile/src/common/data/datasources/data_export_id_local_data_source.dart';
import 'package:client_profile/src/features/delete_account/data/repositories/local_account_data_repository_impl.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTokens extends Mock implements TokenStorage {}

class _MockExportId extends Mock implements DataExportIdLocalDataSource {}

void main() {
  late _MockTokens tokens;
  late _MockExportId exportId;
  late Lock sessionLock;
  late LocalAccountDataRepositoryImpl repository;

  setUp(() {
    tokens = _MockTokens();
    exportId = _MockExportId();
    sessionLock = Lock();
    when(tokens.clearTokens).thenAnswer((_) async {});
    when(exportId.clear).thenAnswer((_) async {});
    repository = LocalAccountDataRepositoryImpl(tokens, exportId, sessionLock);
  });

  test('clears the tokens and the remembered data export', () async {
    expect((await repository.clear()).isRight(), isTrue);

    verify(tokens.clearTokens).called(1);
    verify(exportId.clear).called(1);
  });

  test('clears the pair a running renewal saves', () async {
    final renewed = Completer<void>();
    String? stored = 'old';
    when(tokens.clearTokens).thenAnswer((_) async => stored = null);
    final renewal = sessionLock.synchronized(() async {
      await renewed.future;
      stored = 'new';
    });

    final cleared = repository.clear();
    await pumpEventQueue();
    renewed.complete();
    await renewal;
    await cleared;

    expect(stored, isNull);
  });

  test('a storage error is a failure, not a throw', () async {
    when(tokens.clearTokens).thenThrow(StateError('locked'));

    expect((await repository.clear()).isLeft(), isTrue);
  });
}
