import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockWatchUser extends Mock implements WatchCurrentUserUseCase {}

class _MockHolder extends Mock implements AccountRestrictionHolder {}

void main() {
  late _MockWatchUser watchUser;
  late _MockHolder holder;
  late HoldAccountRestrictionUseCase useCase;

  final restriction = AccountRestriction(
    status: UserStatus.suspended,
    reason: 'Spam',
    blockedUntil: DateTime.utc(2026, 12, 12),
  );

  User user({AccountRestriction? restriction}) => User(
    id: 'user-1',
    email: '',
    status: UserStatus.active,
    isVerified: true,
    createdAt: DateTime.utc(2026),
    restriction: restriction,
  );

  AccountRestrictionReport report({required bool blockedOperation}) =>
      AccountRestrictionReport(
        banned: false,
        statusReason: 'Spam',
        blockedUntil: DateTime.utc(2026, 12, 12),
        blockedOperation: blockedOperation,
      );

  void shown(User? user, {StateStatus status = const StateStatus.success()}) =>
      when(
        () => watchUser.current,
      ).thenReturn(CurrentUserState(user: user, status: status));

  setUpAll(() {
    registerFallbackValue(const AccountRestriction(status: UserStatus.banned));
  });

  setUp(() {
    watchUser = _MockWatchUser();
    holder = _MockHolder();
    useCase = HoldAccountRestrictionUseCase(holder, watchUser);
  });

  test('the reported restriction is held', () {
    shown(user());

    useCase(report(blockedOperation: false));

    verify(() => holder.hold(restriction)).called(1);
  });

  test('a restricted refresh of a shown user loads it again', () {
    shown(user());

    expect(useCase(report(blockedOperation: false)), isTrue);
  });

  test('a restricted refresh during a load does not load again', () {
    shown(user(), status: const StateStatus.loading());

    expect(useCase(report(blockedOperation: false)), isFalse);
  });

  test('a restricted refresh of a guest does not load', () {
    shown(null);

    expect(useCase(report(blockedOperation: false)), isFalse);
  });

  test('a refused operation always loads again', () {
    shown(null, status: const StateStatus.loading());

    expect(useCase(report(blockedOperation: true)), isTrue);
  });

  test('a user who shows this restriction already does not load', () {
    shown(user(restriction: restriction));

    expect(useCase(report(blockedOperation: true)), isFalse);
  });
}
