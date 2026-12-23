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

  group('a link', () {
    late List<String> opened;

    setUp(() {
      opened = [];
      var count = 0;
      bloc.stream.listen((state) {
        if (state.commandCount == count) return;
        count = state.commandCount;
        if (state.command case PushPathCommand(:final path)) opened.add(path);
      });
    });

    test('waits until links may open, then opens once', () async {
      bloc.add(const NavigationEvent.linkOpened('/a'));
      await pumpEventQueue();
      expect(opened, isEmpty);
      expect(bloc.state.heldLink, '/a');

      bloc
        ..add(const NavigationEvent.linksReady())
        ..add(const NavigationEvent.linksReady());
      await pumpEventQueue();

      expect(opened, ['/a']);
      expect(bloc.state.heldLink, isNull);
    });

    test('replaces the one that waits', () async {
      bloc
        ..add(const NavigationEvent.linkOpened('/a'))
        ..add(const NavigationEvent.linkOpened('/b'))
        ..add(const NavigationEvent.linksReady());
      await pumpEventQueue();

      expect(opened, ['/b']);
    });

    test('opens at once when links may open', () async {
      bloc
        ..add(const NavigationEvent.linksReady())
        ..add(const NavigationEvent.linkOpened('/a'))
        ..add(const NavigationEvent.linkOpened('/a'));
      await pumpEventQueue();

      expect(opened, ['/a', '/a']);
      expect(bloc.state.heldLink, isNull);
    });

    test('that waits keeps no command back', () async {
      bloc
        ..add(const NavigationEvent.linkOpened('/a'))
        ..add(const NavigationEvent.pushPath('/b'));
      await pumpEventQueue();

      expect(opened, ['/b']);
      expect(bloc.state.heldLink, '/a');
    });
  });
}
