import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('passes the commands on in the order they were sent', () async {
    final controller = NavigationController();
    addTearDown(controller.dispose);
    final sent = <NavigationCommand>[];
    controller.commands.listen(sent.add);

    controller
      ..openPath('/a', includePrefixMatches: true)
      ..pushPath('/b')
      ..pop(result: 1)
      ..authenticated()
      ..loggedOut()
      ..refreshUser()
      ..accountDeletionRequested(DateTime(2031));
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
  });

  test('drops commands after it is disposed', () async {
    final controller = NavigationController();
    await controller.dispose();

    expect(controller.loggedOut, returnsNormally);
  });
}
