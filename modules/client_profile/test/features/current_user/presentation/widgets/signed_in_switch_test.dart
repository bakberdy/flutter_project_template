import 'package:client_profile/src/features/current_user/data/repositories/in_memory_current_user_repository.dart';
import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/refresh_current_user_use_case.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/watch_current_user_use_case.dart';
import 'package:client_profile/src/features/current_user/presentation/blocs/current_user/current_user_bloc.dart';
import 'package:client_profile/src/features/current_user/presentation/widgets/signed_in_switch.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRefresh extends Mock implements RefreshCurrentUserUseCase {}

void main() {
  late InMemoryCurrentUserRepository holder;

  setUp(() {
    holder = InMemoryCurrentUserRepository();
    sl.registerFactory(
      () => CurrentUserBloc(WatchCurrentUserUseCase(holder), _MockRefresh()),
    );
  });

  tearDown(() async {
    await sl.reset();
    holder.dispose();
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: SignedInSwitch(guest: Text('guest'), signedIn: Text('user')),
    ),
  );

  testWidgets('a guest sees the guest side', (tester) async {
    await pump(tester);

    expect(find.text('guest'), findsOneWidget);
    expect(find.text('user'), findsNothing);
  });

  testWidgets('switches when the person signs in and out', (tester) async {
    await pump(tester);

    holder.hold(CurrentUserState(user: _user));
    await tester.pumpAndSettle();
    expect(find.text('user'), findsOneWidget);

    holder.hold(const CurrentUserState(status: StateStatus.success()));
    await tester.pumpAndSettle();
    expect(find.text('guest'), findsOneWidget);
  });
}

final _user = User(
  id: 'user-1',
  email: 'user@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);
