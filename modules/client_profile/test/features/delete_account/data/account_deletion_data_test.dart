import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/delete_account/data/models/deletion_preview_model/deletion_preview_model.dart';
import 'package:client_profile/src/features/delete_account/data/models/deletion_requested_model/deletion_requested_model.dart';
import 'package:client_profile/src/features/delete_account/data/repositories/account_deletion_repository_impl.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/deletion_fixtures.dart';

class _MockRemote extends Mock implements AccountDeletionRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late AccountDeletionRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(DeletionReason.userRequest));

  setUp(() {
    remote = _MockRemote();
    repository = AccountDeletionRepositoryImpl(remote);
  });

  test('the preview maps the erasure period', () async {
    when(
      () => remote.preview(),
    ).thenAnswer((_) async => const DeletionPreviewModel(erasureDays: 14));

    expect(
      (await repository.preview()).toOption().toNullable()?.props,
      preview.props,
    );
  });

  test('the request maps the latest date of erasure', () async {
    when(
      () => remote.request(any()),
    ).thenAnswer(
      (_) async => DeletionRequestedModel(dueOn: DateTime(2026, 12, 21)),
    );

    final result = await repository.request(DeletionReason.consentWithdrawn);

    expect(result.toOption().toNullable()?.dueOn, DateTime(2026, 12, 21));
    verify(() => remote.request(DeletionReason.consentWithdrawn)).called(1);
  });

  test('an error of the data source is a failure', () async {
    when(() => remote.preview()).thenThrow(StateError('unreadable'));

    expect((await repository.preview()).isLeft(), isTrue);
  });
}
