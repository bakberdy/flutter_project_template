// The person leaves the profile editor with Back while a save still runs.
import 'package:client_app/app/app.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/register_app_objects.dart';

const _save = SampleProfileEditorRemoteDataSource.updateOp;

Future<ClientAppHandle> _openEditor(WidgetTester tester) async {
  final l10n = await ClientAppLocalizations.delegate.load(const Locale('en'));
  final app = await pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerAppObjects,
    viewer: const ClientViewer.signedIn(),
    seed: (_) async => sl<SampleAccountState>().displayName = 'Aigerim',
  );
  await tapMainTab(tester, l10n.mainNavigationProfile);
  expect(app.routeChain.last, UserProfileRoute.name);
  await tester.tap(find.text('Edit profile'));
  await settleApp(tester);
  expect(app.routeChain.last, ProfileEditorRoute.name);
  return app;
}

Finder _input() => find.descendant(
  of: find.byType(DsTextField),
  matching: find.byType(EditableText),
);

Future<void> _saveSlowly(WidgetTester tester, String name) async {
  await tester.enterText(_input(), name);
  await tester.pump();
  FakeCallControl.instance.hold(_save);
  await tester.tap(find.text('Done'));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('Back during a save closes the editor and the profile gets the '
      'new name when the save is done', (tester) async {
    final app = await _openEditor(tester);
    await _saveSlowly(tester, 'Aigerim Nur');

    await tester.binding.handlePopRoute();
    await settleApp(tester);
    expect(app.routeChain.last, UserProfileRoute.name);
    expect(find.text('Aigerim'), findsOneWidget);

    FakeCallControl.instance.release(_save);
    await settleApp(tester);
    expect(find.text('Aigerim Nur'), findsOneWidget);
    expect(app.routeChain.last, UserProfileRoute.name);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a save of an earlier opening leaves a newer one alone', (
    tester,
  ) async {
    final app = await _openEditor(tester);
    await _saveSlowly(tester, 'Aigerim Nur');
    await tester.binding.handlePopRoute();
    await settleApp(tester);

    await tester.tap(find.text('Edit profile'));
    await settleApp(tester);
    await tester.enterText(_input(), 'Another');
    await tester.pump();
    FakeCallControl.instance.release(_save);
    await settleApp(tester);

    expect(app.routeChain.last, ProfileEditorRoute.name);
    expect(
      tester.widget<EditableText>(_input()).controller.text,
      'Another',
    );
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.text('Done'));
    await settleApp(tester);
    expect(app.routeChain.last, UserProfileRoute.name);
    expect(find.text('Another'), findsOneWidget);
  });

  testWidgets('a save that fails after Back says nothing', (tester) async {
    final app = await _openEditor(tester);
    FakeCallControl.instance.failNext(_save);
    await _saveSlowly(tester, 'Aigerim Nur');
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    FakeCallControl.instance.release(_save);
    await settleApp(tester);

    expect(app.routeChain.last, UserProfileRoute.name);
    expect(find.text('Aigerim'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a save that ends while the editor still slides out closes '
      'nothing else', (tester) async {
    final app = await _openEditor(tester);
    await _saveSlowly(tester, 'Aigerim Nur');
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    FakeCallControl.instance.release(_save);
    await settleApp(tester);

    expect(app.routeChain.last, UserProfileRoute.name);
    expect(find.text('Aigerim Nur'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });
}
