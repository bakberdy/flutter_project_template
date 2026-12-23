import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

const _phone = '+70000000000';

/// What a page of a flow carries; its own text has the value.
class _ContactArgs {
  const _ContactArgs(this.phone);

  final String phone;

  @override
  String toString() => '_ContactArgs(phone: $phone)';
}

Route<void> _page(String name) => PageRouteBuilder<void>(
  settings: RouteSettings(name: name, arguments: const _ContactArgs(_phone)),
  pageBuilder: (_, _, _) => const SizedBox(),
);

void main() {
  late Talker talker;

  setUp(() => talker = Talker(settings: TalkerSettings(useConsoleLogs: false)));

  /// The navigator of an app that logs its routes, with only the first page
  /// open and nothing logged yet.
  Future<NavigatorState> pumpNavigator(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [RouteLogObserver(talker)],
        home: const SizedBox(),
      ),
    );
    talker.cleanHistory();
    return tester.state<NavigatorState>(find.byType(Navigator));
  }

  List<String?> messages() => [
    for (final entry in talker.history) entry.message,
  ];

  testWidgets('names a page that opens and closes, never its arguments', (
    tester,
  ) async {
    final navigator = await pumpNavigator(tester);

    final page = _page('ContactRoute');
    navigator.push(page);
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();

    expect('${page.settings.arguments}', contains(_phone));
    expect(messages(), ['Opened ContactRoute', 'Closed ContactRoute']);
    expect(
      talker.history.map((entry) => entry.generateTextMessage()).join('\n'),
      isNot(contains(_phone)),
    );
  });

  testWidgets('a page that is removed or replaced closes too', (tester) async {
    final navigator = await pumpNavigator(tester);

    final removed = _page('RemovedRoute');
    navigator.push(removed);
    await tester.pumpAndSettle();
    navigator.removeRoute(removed);
    await tester.pumpAndSettle();
    navigator.push(_page('OldRoute'));
    await tester.pumpAndSettle();
    navigator.pushReplacement<void, void>(_page('NewRoute'));
    await tester.pumpAndSettle();

    expect(messages(), [
      'Opened RemovedRoute',
      'Closed RemovedRoute',
      'Opened OldRoute',
      'Closed OldRoute',
      'Opened NewRoute',
    ]);
  });

  testWidgets('a dialog without a name is logged by its type', (tester) async {
    final navigator = await pumpNavigator(tester);

    navigator.push(
      RawDialogRoute<void>(pageBuilder: (_, _, _) => const SizedBox()),
    );
    await tester.pumpAndSettle();

    expect(messages(), ['Opened RawDialogRoute<void>']);
  });
}
