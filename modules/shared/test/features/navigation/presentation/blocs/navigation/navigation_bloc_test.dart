import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  late NavigationBloc bloc;

  setUp(() => bloc = NavigationBloc());
  tearDown(() => bloc.close());

  test('passes the commands on in the order they were sent', () async {
    final sent = <NavigationCommand>[];
    bloc.stream.listen((state) {
      final command = state.command;
      if (command != null) sent.add(command);
    });

    bloc
      ..add(const NavigationEvent.openPath('/a', includePrefixMatches: true))
      ..add(const NavigationEvent.pushPath('/b'))
      ..add(const NavigationEvent.pop(result: 1))
      ..add(const NavigationEvent.authenticated())
      ..add(const NavigationEvent.loggedOut())
      ..add(const NavigationEvent.userRefreshRequested())
      ..add(NavigationEvent.accountDeletionRequested(DateTime(2031)));
    await pumpEventQueue();

    expect(sent, [
      isA<OpenPathCommand>()
          .having((command) => command.path, 'path', '/a')
          .having((command) => command.includePrefixMatches, 'prefix', true),
      isA<PushPathCommand>().having((command) => command.path, 'path', '/b'),
      isA<PopCommand>().having((command) => command.result, 'result', 1),
      isA<AuthenticatedCommand>(),
      isA<LoggedOutCommand>(),
      isA<RefreshUserCommand>(),
      isA<AccountDeletionRequestedCommand>().having(
        (command) => command.dueOn,
        'dueOn',
        DateTime(2031),
      ),
    ]);
    expect(bloc.state.commandCount, 7);
  });

  test('counts equal commands in a row separately', () async {
    bloc
      ..add(const NavigationEvent.loggedOut())
      ..add(const NavigationEvent.loggedOut());
    await pumpEventQueue();

    expect(bloc.state.commandCount, 2);
  });

  test('keeps the requested tab until it is taken', () async {
    bloc.add(const NavigationEvent.tabRequested(ClientMainTab.notifications));
    await pumpEventQueue();
    expect(bloc.state.requestedTab, ClientMainTab.notifications);

    bloc.add(const NavigationEvent.loggedOut());
    await pumpEventQueue();
    expect(bloc.state.requestedTab, ClientMainTab.notifications);

    bloc.add(const NavigationEvent.tabTaken());
    await pumpEventQueue();
    expect(bloc.state.requestedTab, isNull);
  });
}
