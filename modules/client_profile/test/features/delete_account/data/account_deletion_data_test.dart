import 'package:client_profile/src/features/delete_account/data/api/account_deletion_api.dart';
import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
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

  test('the preview maps the counts', () async {
    when(() => remote.preview()).thenAnswer(
      (_) async => UserDeletionPreviewResponse.fromJson({
        'future_organized_events': 2,
        'notified_participants': 9,
        'active_joins': 1,
        'waitlist_entries': 3,
        'erasure_working_days': 15,
      }),
    );

    expect((await repository.preview()).toOption().toNullable(), preview);
  });

  test('the request maps the latest date of erasure', () async {
    when(() => remote.request(any())).thenAnswer(
      (_) async => UserDeletionResponse.fromJson({
        'status': 'deletion_requested',
        'requested_at': '2026-11-30T10:00:00Z',
        'deletion_due_on': '2026-12-21',
      }),
    );

    final result = await repository.request(DeletionReason.consentWithdrawn);

    expect(result.toOption().toNullable()?.dueOn, DateTime(2026, 12, 21));
    verify(() => remote.request(DeletionReason.consentWithdrawn)).called(1);
  });

  test('a date that cannot be read is a failure', () async {
    when(() => remote.request(any())).thenAnswer(
      (_) async => UserDeletionResponse.fromJson({
        'status': 'deletion_requested',
        'requested_at': '2026-11-30T10:00:00Z',
        'deletion_due_on': 'soon',
      }),
    );

    expect(
      (await repository.request(DeletionReason.userRequest)).isLeft(),
      isTrue,
    );
  });

  test('a malformed answer is a failure', () async {
    when(() => remote.preview()).thenAnswer(
      (_) async => UserDeletionPreviewResponse.fromJson(<String, Object?>{}),
    );

    expect((await repository.preview()).isLeft(), isTrue);
  });
}
