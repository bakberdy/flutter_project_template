import 'package:client_profile/src/features/profile_tab/presentation/widgets/signed_in_switch.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockLoad extends Mock implements LoadCurrentUserUseCase {}

class _MockReadRestriction extends Mock
    implements ReadAccountRestrictionUseCase {}

void main() {
  late UserBloc bloc;

  setUp(() {
    registerFallbackValue(const NoParams());
    final load = _MockLoad();
    when(() => load.connect(any()))
        .thenAnswer((_) => Stream.value(Right(_user)));
    bloc = UserBloc(load, _MockReadRestriction(), null);
  });

  tearDown(() => bloc.close());

  /// The bloc runs outside the test's fake time: let it deliver first.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
  }

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: BlocProvider.value(
        value: bloc,
        child: const SignedInSwitch(
          guest: Text('guest'),
          signedIn: Text('user'),
        ),
      ),
    ),
  );

  testWidgets('a guest sees the guest side', (tester) async {
    await pump(tester);

    expect(find.text('guest'), findsOneWidget);
    expect(find.text('user'), findsNothing);
  });

  testWidgets('switches when the person signs in and out', (tester) async {
    await pump(tester);
    bloc.add(const UserEvent.refreshRequested());
    await settle(tester);
    expect(find.text('user'), findsOneWidget);

    bloc.add(const UserEvent.signedOut());
    await settle(tester);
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
