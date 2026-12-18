import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_profile/src/features/profile/data/datasources/sample_user_profile_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  late SampleAccountState account;
  late SampleBehavior behavior;
  late SampleUserProfileRemoteDataSource source;

  setUp(() {
    account = SampleAccountState();
    behavior = SampleBehavior();
    source = SampleUserProfileRemoteDataSource(account, behavior);
  });

  test('answers with the sample account', () async {
    final record = await source.getCurrentUser();

    expect(record.userId, SampleAccountState.initialUserId);
    expect(record.status, UserStatus.active);
    expect(record.displayName, 'Alex Morgan');
    expect(record.phoneVerified, isTrue);
  });

  test('shows the status the account was switched to', () async {
    account.status = UserStatus.suspended;

    expect((await source.getCurrentUser()).status, UserStatus.suspended);
  });

  test('every call goes through the switches', () async {
    behavior.offline = true;

    await expectLater(source.getCurrentUser(), throwsA(isA<Exception>()));
    await expectLater(source.logOut(), throwsA(isA<Exception>()));
    expect(behavior.calls(SampleUserProfileRemoteDataSource.logOutOp), 1);
  });

  test('sign out succeeds when nothing is switched', () async {
    await source.logOut();

    expect(behavior.calls(SampleUserProfileRemoteDataSource.logOutOp), 1);
  });
}
