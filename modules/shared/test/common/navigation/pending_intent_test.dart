import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockStackRouter extends Mock implements StackRouter {}

class MockPendingIntentWriter extends Mock implements PendingIntentWriter {}

void main() {
  setUpAll(() => registerFallbackValue(const PendingAction(type: 'x')));

  group('PendingActionRegistry', () {
    PendingActionHandler handler(String label) =>
        PendingActionHandler(label: (_) => label, run: (_, _) async {});

    test('finds the handler of a registered type only', () {
      final registry = PendingActionRegistry()
        ..register('join_event', handler('join'));

      expect(registry.hasHandler('join_event'), isTrue);
      expect(registry.handlerFor('join_event'), isNotNull);
      expect(registry.hasHandler('create_event'), isFalse);
      expect(registry.handlerFor('create_event'), isNull);
    });

    test('a later registration replaces the earlier one', () {
      final first = handler('first');
      final second = handler('second');
      final registry = PendingActionRegistry()
        ..register('join_event', first)
        ..register('join_event', second);

      expect(registry.handlerFor('join_event'), same(second));
    });
  });

  group('PendingIntent', () {
    test('compares by value', () {
      expect(
        const PendingDestination.tab(ClientMainTab.profile),
        const PendingDestination.tab(ClientMainTab.profile),
      );
      expect(
        const PendingDestination.tab(ClientMainTab.profile),
        isNot(const PendingDestination.tab(ClientMainTab.home)),
      );
      expect(
        const PendingAction(type: 'join_event', argument: 'e'),
        isNot(const PendingAction(type: 'join_event')),
      );
    });
  });

  group('startSignIn', () {
    late MockStackRouter router;
    late MockPendingIntentWriter writer;
    late BuildContext context;

    setUp(() {
      router = MockStackRouter();
      writer = MockPendingIntentWriter();
      when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
      when(() => writer.write(any())).thenAnswer((_) async {});
    });

    Future<void> pump(WidgetTester tester) => tester.pumpWidget(
      RepositoryProvider<PendingIntentWriter>.value(
        value: writer,
        child: StackRouterScope(
          controller: router,
          stateHash: 0,
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    testWidgets('writes the intent, then opens the sign-in path', (
      tester,
    ) async {
      await pump(tester);
      const intent = PendingDestination.tab(ClientMainTab.home);

      await context.startSignIn(intent: intent, mode: SignInMode.register);

      verifyInOrder([
        () => writer.write(intent),
        () => router.pushPath<Object?>(
          ClientAuthPaths.signInWith(mode: 'register'),
        ),
      ]);
    });

    testWidgets('without an intent only the path opens', (tester) async {
      await pump(tester);

      await context.startSignIn();

      verifyNever(() => writer.write(any()));
      verify(
        () => router.pushPath<Object?>(
          ClientAuthPaths.signInWith(mode: 'signIn'),
        ),
      ).called(1);
    });
  });
}
