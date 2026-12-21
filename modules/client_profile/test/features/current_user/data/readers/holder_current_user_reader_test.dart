import 'package:client_profile/src/features/current_user/data/readers/holder_current_user_reader.dart';
import 'package:client_profile/src/features/current_user/data/repositories/in_memory_current_user_repository.dart';
import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('reads the id and the name of the held user', () {
    final holder = InMemoryCurrentUserRepository();
    addTearDown(holder.dispose);
    final reader = HolderCurrentUserReader(holder);

    expect(reader.userId, isNull);
    expect(reader.displayName, isNull);

    holder.hold(
      CurrentUserState(
        user: User(
          id: 'user-1',
          email: 'user@example.com',
          displayName: 'Ada',
          status: UserStatus.active,
          isVerified: true,
          createdAt: DateTime.utc(2026),
        ),
      ),
    );

    expect(reader.userId, 'user-1');
    expect(reader.displayName, 'Ada');
  });
}
