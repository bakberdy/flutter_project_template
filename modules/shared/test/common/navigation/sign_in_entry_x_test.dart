import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockStackRouter extends Mock implements StackRouter {}

void main() {
  late MockStackRouter router;
  late BuildContext context;

  setUp(() {
    router = MockStackRouter();
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    StackRouterScope(
      controller: router,
      stateHash: 0,
      child: Builder(
        builder: (c) {
          context = c;
          return const SizedBox.shrink();
        },
      ),
    ),
  );

  testWidgets('opens the sign-in path with the mode', (tester) async {
    await pump(tester);

    context.startSignIn(mode: SignInMode.register);

    verify(
      () => router.pushPath<Object?>(
        ClientAuthPaths.signInWith(mode: 'register'),
      ),
    ).called(1);
  });

  testWidgets('the default mode is sign-in', (tester) async {
    await pump(tester);

    context.startSignIn();

    verify(
      () => router.pushPath<Object?>(
        ClientAuthPaths.signInWith(mode: 'signIn'),
      ),
    ).called(1);
  });
}
