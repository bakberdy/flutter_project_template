import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockUserBloc extends Mock implements UserBloc {}

void main() {
  test('reads the id of the user the bloc holds, null for a guest', () {
    final bloc = _MockUserBloc();
    final reader = UserBlocCurrentUserReader(bloc);

    when(() => bloc.state).thenReturn(const UserState());
    expect(reader.userId, isNull);

    when(() => bloc.state).thenReturn(
      UserState(
        user: User(
          id: 'user-1',
          email: '',
          role: UserRole.user,
          status: UserStatus.active,
          isVerified: true,
          createdAt: DateTime.utc(2026),
        ),
        status: const StateStatus.success(),
      ),
    );
    expect(reader.userId, 'user-1');
  });
}
