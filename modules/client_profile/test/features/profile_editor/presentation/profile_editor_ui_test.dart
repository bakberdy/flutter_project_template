// The profile editor (BRQ-02 S4.1, R14, BRQ-01 R11): fields, validation,
// save, leaving with unsaved changes and the loading state of Done, on the
// real route, bloc, use cases and repositories with the profile server and
// the catalogs faked.
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../own_profile/support/own_profile_host.dart';
import '../../own_profile/support/profile_ui_finders.dart';

const _member = ClientViewer.signedIn();

late ClientProfileLocalizations _l10n;

final _routes = [profileEditorHostRoute, ownProfileHostRoute];

Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ClientViewer viewer = _member,
  String path = OwnProfileTestPaths.editor,
  void Function(FakeCallControl calls)? before,
  Size size = clientPhoneSize,
  double textScale = 1,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  _l10n = await ClientProfileLocalizations.delegate.load(locale);
  sl<FakeProfileServer>()
    ..languageCode = locale.languageCode
    ..seedOwn();
  before?.call(FakeCallControl.instance);
  return pumpClientRoutes(
    tester,
    routes: _routes,
    path: path,
    locale: locale,
    size: size,
    textScale: textScale,
  );
}

Finder _nameInput() => find.descendant(
  of: find.byType(DsTextField),
  matching: find.byType(EditableText),
);

Finder _modalButton(String label) => find.descendant(
  of: find.byType(DsModalAppBar),
  matching: find.widgetWithText(DsButton, label),
);

Finder _done() => _modalButton(_l10n.profileEditorDone);

Finder _cancel() => _modalButton(_l10n.profileEditorCancel);

bool _doneEnabled(WidgetTester tester) =>
    tester.widget<DsModalAppBar>(find.byType(DsModalAppBar)).onConfirm != null;

Future<void> _enterName(WidgetTester tester, String name) async {
  await tester.enterText(_nameInput(), name);
  await tester.pump();
}

void main() {
  group('the fields', () {
    testWidgets('show the saved values; Done waits for a change', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.text(_l10n.profileEditTitle), findsOneWidget);
      expect(find.byType(DsTextField), findsOneWidget);
      expect(find.byType(DsMultiSelect<String>), findsNWidgets(2));
      expect(find.byType(DsSelectField<String>), findsOneWidget);
      expect(
        tester.widget<EditableText>(_nameInput()).controller.text,
        'Aigerim',
      );
      // Avatar and cover are changed from the own profile only (R14).
      expect(find.byType(DsAvatar), findsNothing);
      expect(_doneEnabled(tester), isFalse);
      await _enterName(tester, 'Aigerim K');
      expect(_doneEnabled(tester), isTrue);
      await _enterName(tester, 'Aigerim');
      expect(_doneEnabled(tester), isFalse);
    });

    testWidgets('show the name rule as the helper text', (tester) async {
      await _pump(tester);
      expect(find.text(_l10n.profileEditorNameHelper(2, 40)), findsOneWidget);
    });

    testWidgets('the city opens as an overlay above the content', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.byType(DsSelectField<String>));
      await settleClient(tester);
      expect(find.text('Astana'), findsOneWidget);
      // The editor stays under the overlay: no new page was pushed.
      expect(find.byType(DsModalAppBar), findsOneWidget);
      expect(find.byType(ModalBarrier), findsWidgets);
    });

    testWidgets('a chosen city is saved', (tester) async {
      await _pump(tester);
      await tester.tap(find.byType(DsSelectField<String>));
      await settleClient(tester);
      await tester.tap(find.text('Astana'));
      await settleClient(tester);
      expect(_doneEnabled(tester), isTrue);
      await tester.tap(_done());
      await settleClient(tester);
      expect(sl<FakeProfileServer>().own.cityId, 'city-astana');
    });

    testWidgets('chosen languages are saved', (tester) async {
      await _pump(tester);
      await tester.tap(find.text(_l10n.profileEditorAdd).last);
      await settleClient(tester);
      await tester.tap(find.text(_l10n.ownProfileLanguageKk));
      await settleClient(tester);
      await tester.tap(
        find.widgetWithText(DsButton, _l10n.profileEditorDone).last,
      );
      await settleClient(tester);
      expect(_doneEnabled(tester), isTrue);
      await tester.tap(_done());
      await settleClient(tester);
      expect(sl<FakeProfileServer>().own.languages, contains('kk'));
    });
  });

  group('in Russian and Kazakh', () {
    for (final locale in const [Locale('ru'), Locale('kk')]) {
      testWidgets('the fields and the name rule in ${locale.languageCode}', (
        tester,
      ) async {
        await _pump(tester, locale: locale);
        expect(find.text(_l10n.profileEditTitle), findsOneWidget);
        expect(find.text(_l10n.profileEditorNameHelper(2, 40)), findsOneWidget);
        await _enterName(tester, 'A');
        await tester.tap(_done());
        await settleClient(tester);
        expect(find.text(_l10n.profileEditorNameTooShort(2)), findsOneWidget);
        // The catalogs come in the interface language.
        expect(find.text('Алматы'), findsOneWidget);
      });
    }
  });

  group('who may edit', () {
    testWidgets('a guest gets no fields: the 401 is an error state', (
      tester,
    ) async {
      await _pump(tester, viewer: ClientViewer.guest);
      expect(find.byType(DsTextField), findsNothing);
      expect(find.byType(DsAnswerPage), findsOneWidget);
      expect(_doneEnabled(tester), isFalse);
    });
  });

  group('name validation', () {
    testWidgets('a name of one character sends nothing and tells the rule', (
      tester,
    ) async {
      await _pump(tester);
      await _enterName(tester, 'A');
      await tester.tap(_done());
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(
          FakeProfileEditorRemoteDataSource.updateOp,
        ),
        0,
      );
      expect(find.text(_l10n.profileEditorNameTooShort(2)), findsOneWidget);
      expect(sl<FakeProfileServer>().own.displayName, 'Aigerim');
    });

    testWidgets('a blank name sends nothing and tells the rule', (
      tester,
    ) async {
      await _pump(tester);
      await _enterName(tester, '    ');
      await tester.tap(_done());
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(
          FakeProfileEditorRemoteDataSource.updateOp,
        ),
        0,
      );
      expect(find.text(_l10n.profileEditorNameTooShort(2)), findsOneWidget);
    });

    testWidgets('the field takes at most 40 characters', (tester) async {
      await _pump(tester);
      await _enterName(tester, 'A' * 60);
      expect(
        tester.widget<EditableText>(_nameInput()).controller.text.length,
        40,
      );
    });

    testWidgets('a name the server refuses by the Community Rules shows under '
        'the field', (tester) async {
      await _pump(tester);
      await _enterName(tester, 'Admin');
      await tester.tap(_done());
      await settleClient(tester);
      expect(find.text(_l10n.profileEditorNameNotAllowed), findsOneWidget);
      expect(findSnackbar(), findsNothing);
      expect(sl<FakeProfileServer>().own.displayName, 'Aigerim');
    });

    testWidgets('an error clears when the name changes again', (tester) async {
      await _pump(tester);
      await _enterName(tester, 'A');
      await tester.tap(_done());
      await settleClient(tester);
      expect(find.text(_l10n.profileEditorNameTooShort(2)), findsOneWidget);
      await _enterName(tester, 'Al');
      expect(find.text(_l10n.profileEditorNameTooShort(2)), findsNothing);
    });
  });

  group('save', () {
    testWidgets('sends the trimmed name, says Saved and the own profile '
        'reloads with it', (tester) async {
      await _pump(tester, path: OwnProfileTestPaths.host);
      await tester.tap(find.widgetWithText(DsButton, _l10n.ownProfileEdit));
      await settleClient(tester);
      await _enterName(tester, '  Aigerim Nurlankyzy  ');
      // The request takes a frame, as on the network: the editor then closes
      // by itself.
      const op = FakeProfileEditorRemoteDataSource.updateOp;
      FakeCallControl.instance.hold(op);
      await tester.tap(_done());
      await tester.pump(const Duration(milliseconds: 50));
      FakeCallControl.instance.release(op);
      await settleClient(tester);
      expect(
        sl<FakeProfileServer>().own.displayName,
        'Aigerim Nurlankyzy',
        reason: 'the name is saved trimmed',
      );
      expect(findSnackbarText(_l10n.profileEditorSaved), findsOneWidget);
      // Back on the own profile, reloaded (S4.1 -> S1).
      expect(find.byType(DsModalAppBar), findsNothing);
      expect(find.text('Aigerim Nurlankyzy'), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(FakeOwnProfileRemoteDataSource.getOp),
        2,
      );
    });

    testWidgets('a failed save tells the failure and keeps the draft', (
      tester,
    ) async {
      await _pump(tester);
      await _enterName(tester, 'Aigerim K');
      FakeCallControl.instance.failNext(
        FakeProfileEditorRemoteDataSource.updateOp,
      );
      await tester.tap(_done());
      await settleClient(tester);
      expect(findSnackbar(), findsOneWidget);
      expect(find.text(_l10n.profileEditorSaved), findsNothing);
      expect(sl<FakeProfileServer>().own.displayName, 'Aigerim');
      expect(
        tester.widget<EditableText>(_nameInput()).controller.text,
        'Aigerim K',
      );
      expect(_doneEnabled(tester), isTrue);
    });

    testWidgets('a catalog item the server no longer knows: a message and '
        'the catalogs load again', (tester) async {
      await _pump(tester);
      await _enterName(tester, 'Aigerim K');
      FakeCallControl.instance.failNext(
        FakeProfileEditorRemoteDataSource.updateOp,
        statusCode: 422,
        errorCode: 'CATALOG_ITEM_INVALID',
      );
      await tester.tap(_done());
      await settleClient(tester);
      expect(
        findSnackbarText(_l10n.profileEditorCatalogInvalid),
        findsOneWidget,
      );
      expect(
        FakeCallControl.instance.calls(FakeCatalogRemoteDataSource.citiesOp),
        2,
      );
    });
  });

  group('leaving with unsaved changes', () {
    Future<ClientTestRouter> pumpEditorOnProfile(WidgetTester tester) async {
      final shell = await _pump(tester, path: OwnProfileTestPaths.host);
      await tester.tap(find.widgetWithText(DsButton, _l10n.ownProfileEdit));
      await settleClient(tester);
      return shell;
    }

    testWidgets('without a change Cancel closes at once', (tester) async {
      await pumpEditorOnProfile(tester);
      await tester.tap(_cancel());
      await settleClient(tester);
      expect(find.byType(DsModalAppBar), findsNothing);
      expect(find.text(_l10n.profileEditDiscardChangesTitle), findsNothing);
    });

    testWidgets('with a change it asks first; Dismiss stays', (tester) async {
      await pumpEditorOnProfile(tester);
      await _enterName(tester, 'Aigerim K');
      await tester.tap(_cancel());
      await settleClient(tester);
      expect(find.text(_l10n.profileEditDiscardChangesTitle), findsOneWidget);
      await tester.tap(find.text(_l10n.dismiss));
      await settleClient(tester);
      expect(find.byType(DsModalAppBar), findsOneWidget);
      expect(
        tester.widget<EditableText>(_nameInput()).controller.text,
        'Aigerim K',
      );
    });

    testWidgets('Discard leaves and changes nothing', (tester) async {
      await pumpEditorOnProfile(tester);
      await _enterName(tester, 'Aigerim K');
      await tester.tap(_cancel());
      await settleClient(tester);
      await tester.tap(find.text(_l10n.profileEditDiscardChanges));
      await settleClient(tester);
      expect(find.byType(DsModalAppBar), findsNothing);
      expect(
        FakeCallControl.instance.calls(
          FakeProfileEditorRemoteDataSource.updateOp,
        ),
        0,
      );
      expect(sl<FakeProfileServer>().own.displayName, 'Aigerim');
      expect(find.text('Aigerim'), findsOneWidget);
    });
  });

  group('load states', () {
    testWidgets('offline shows the offline state with Retry, no fields', (
      tester,
    ) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(FakeProfileEditorRemoteDataSource.getOp),
      );
      expect(find.text(_l10n.ownProfileOfflineTitle), findsOneWidget);
      expect(find.byType(DsTextField), findsNothing);
      expect(_doneEnabled(tester), isFalse);
    });

    testWidgets('the first load shows the loading state', (tester) async {
      await _pump(
        tester,
        before: (calls) => calls.hold(FakeProfileEditorRemoteDataSource.getOp),
      );
      expect(find.text(_l10n.ownProfileLoadingTitle), findsOneWidget);
      expect(find.byType(DsTextField), findsNothing);
      FakeCallControl.instance.release(FakeProfileEditorRemoteDataSource.getOp);
      await settleClient(tester);
      expect(find.byType(DsTextField), findsOneWidget);
    });

    testWidgets('an empty city catalog is an error, not a form', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _l10n = await ClientProfileLocalizations.delegate.load(
        const Locale('en'),
      );
      sl<FakeCatalogRemoteDataSource>().seededCities.clear();
      await pumpClientRoutes(
        tester,
        routes: _routes,
        path: OwnProfileTestPaths.editor,
      );
      expect(find.byType(DsTextField), findsNothing);
      expect(find.byType(DsAnswerPage), findsOneWidget);
    });
  });

  group('loading shows on the button that started the action', () {
    testWidgets('Done while saving', (tester) async {
      await _pump(tester);
      await _enterName(tester, 'Aigerim K');
      await expectActionLoadsOnItsButton(
        tester,
        button: _done(),
        operation: FakeProfileEditorRemoteDataSource.updateOp,
      );
    });

    testWidgets('Done while saving, the save fails', (tester) async {
      await _pump(tester);
      await _enterName(tester, 'Aigerim K');
      await expectActionLoadsOnItsButton(
        tester,
        button: _done(),
        operation: FakeProfileEditorRemoteDataSource.updateOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
    });

    testWidgets('Retry of the first load', (tester) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(FakeProfileEditorRemoteDataSource.getOp),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: find.widgetWithText(DsButton, _l10n.ownProfileRetry),
        operation: FakeProfileEditorRemoteDataSource.getOp,
      );
      expect(find.byType(DsTextField), findsOneWidget);
    });

    testWidgets('Retry of the first load, failing again', (tester) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(FakeProfileEditorRemoteDataSource.getOp),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: find.widgetWithText(DsButton, _l10n.ownProfileRetry),
        operation: FakeProfileEditorRemoteDataSource.getOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(DsTextField), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('profile editor with a long name', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeProfileServer>().seedOwn(
        displayName: 'Aliya-Gulnara Zhaksylykova-Bekmuratkyz',
        interestIds: [
          for (final category
              in sl<FakeCatalogRemoteDataSource>().seededCategories)
            category.id,
        ],
        languages: const ['ru', 'kk', 'en', 'other'],
      );
      await layout.pump(
        tester,
        routes: _routes,
        path: OwnProfileTestPaths.editor,
      );
      expect(find.byType(DsTextField), findsOneWidget);
    });
  });
}
