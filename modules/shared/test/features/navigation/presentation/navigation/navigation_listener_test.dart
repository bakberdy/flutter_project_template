import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRouter extends Mock implements StackRouter {}

void main() {
  late NavigationController controller;
  late _MockRouter router;
  late List<String> calls;
  late List<Object> errors;

  setUp(() {
    controller = NavigationController();
    router = _MockRouter();
    calls = [];
    errors = [];
    when(
      () => router.navigatePath(
        any(),
        includePrefixMatches: any(named: 'includePrefixMatches'),
      ),
    ).thenAnswer((_) async {});
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
    when(() => router.maybePopTop<Object>(any())).thenAnswer((_) async => true);
  });

  tearDown(() => controller.dispose());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    NavigationListener(
      controller: controller,
      router: router,
      onAuthenticated: () => calls.add('authenticated'),
      onLoggedOut: () => calls.add('loggedOut'),
      onRefreshUser: () => calls.add('refreshUser'),
      onAccountDeletionRequested: (dueOn) =>
          calls.add('deletion ${dueOn.year}'),
      onNavigationError: (error, _) => errors.add(error),
      child: const SizedBox(),
    ),
  );

  testWidgets('runs the navigation commands on the router', (tester) async {
    await pump(tester);

    controller
      ..openPath('/a', includePrefixMatches: true)
      ..pushPath('/b')
      ..pop(result: 1);
    await tester.pump();

    verify(() => router.navigatePath('/a', includePrefixMatches: true));
    verify(() => router.pushPath<Object?>('/b'));
    verify(() => router.maybePopTop<Object>(1));
  });

  testWidgets('hands the session commands to the callbacks', (tester) async {
    await pump(tester);

    controller
      ..authenticated()
      ..loggedOut()
      ..refreshUser()
      ..accountDeletionRequested(DateTime(2031));
    await tester.pump();

    expect(calls, [
      'authenticated',
      'loggedOut',
      'refreshUser',
      'deletion 2031',
    ]);
  });

  testWidgets('reports a failed command and runs the next one', (
    tester,
  ) async {
    when(
      () => router.pushPath<Object?>(any()),
    ).thenAnswer((_) async => throw StateError('broke'));
    await pump(tester);

    controller
      ..pushPath('/b')
      ..loggedOut();
    await tester.pump();

    expect(errors, [isA<StateError>()]);
    expect(calls, ['loggedOut']);
  });

  testWidgets('stops listening once it is gone', (tester) async {
    await pump(tester);
    await tester.pumpWidget(const SizedBox());

    controller.loggedOut();
    await tester.pump();

    expect(calls, isEmpty);
  });
}
