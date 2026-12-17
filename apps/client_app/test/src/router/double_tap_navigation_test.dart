// A double tap (two taps 50-100 ms apart) in the real app: the second tap
// never reaches the page the first one opened, and a page is never stacked
// on itself.
import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_events/client_events.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ClientAppHandle> _feedWithPlaces(WidgetTester tester) => pumpClientApp(
  tester,
  app: const App(),
  registerApp: registerSessionObjects,
  viewer: const ClientViewer.signedIn(),
  seed: (_) async => sl<FakePopularPlacesRemoteDataSource>().seed(const [
    (id: 'p-1', name: 'Central Park', kind: null, street: null),
    (id: 'p-2', name: 'Arbat', kind: null, street: null),
  ]),
);

int _placePages(ClientAppHandle app) =>
    app.rootStack.where((name) => name == PlacePageRoute.name).length;

void main() {
  testWidgets('a double tap on a place card opens one page', (tester) async {
    final app = await _feedWithPlaces(tester);
    final card = find.text('Central Park');
    expect(card, findsOneWidget);

    await tester.tap(card);
    await pumpBetweenTaps(tester);
    await tester.tap(card, warnIfMissed: false);
    await app.settle();

    expect(_placePages(app), 1);
  });

  testWidgets('two taps on a place card in one frame open one page', (
    tester,
  ) async {
    final app = await _feedWithPlaces(tester);
    final card = find.text('Central Park');

    // Both taps land before the first push shows: only the route guard can
    // tell the second one is the same page.
    await tester.tap(card);
    await tester.tap(card);
    await app.settle();

    expect(_placePages(app), 1);
    // One Back leaves it.
    await app.router.maybePop();
    await app.settle();
    expect(_placePages(app), 0);
  });
}
