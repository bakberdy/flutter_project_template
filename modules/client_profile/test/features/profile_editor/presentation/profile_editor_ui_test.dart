// The profile editor: the field, validation, save, leaving with unsaved
// changes and the loading state of Done, on the real route, bloc, use cases
// and repositories with the sample data sources.
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/profile_editor/presentation/profile_editor_presentation.dart';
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
  sl<SampleAccountState>().displayName = 'Aigerim';
  before?.call(FakeCallControl.instance);
  return pumpClientRoutes(
    tester,
    routes: _routes,
    path: path,
    locale: locale,
    size: size,
    textScale: textScale,
    wrap: (app) => ProfileEditorHost(child: app),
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
    testWidgets('show the saved name; Done waits for a change', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.text(_l10n.profileEditTitle), findsOneWidget);
      expect(find.byType(DsTextField), findsOneWidget);
      expect(
        tester.widget<EditableText>(_nameInput()).controller.text,
        'Aigerim',
      );
      // The avatar is changed from the own profile only.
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
          SampleProfileEditorRemoteDataSource.updateOp,
        ),
        0,
      );
      expect(find.text(_l10n.profileEditorNameTooShort(2)), findsOneWidget);
      expect(sl<SampleAccountState>().displayName, 'Aigerim');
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
          SampleProfileEditorRemoteDataSource.updateOp,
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

    testWidgets('a name the server refuses by the community rules shows under '
        'the field', (tester) async {
      await _pump(tester);
      await _enterName(tester, 'Admin');
      await tester.tap(_done());
      await settleClient(tester);
      expect(find.text(_l10n.profileEditorNameNotAllowed), findsOneWidget);
      expect(findSnackbar(), findsNothing);
      expect(sl<SampleAccountState>().displayName, 'Aigerim');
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
      await tester.tap(find.widgetWithText(DsButton, _l10n.accountEditProfile));
      await settleClient(tester);
      await _enterName(tester, '  Aigerim Nurlankyzy  ');
      // The request takes a frame, as on the network: the editor then closes
      // by itself.
      const op = SampleProfileEditorRemoteDataSource.updateOp;
      FakeCallControl.instance.hold(op);
      await tester.tap(_done());
      await tester.pump(const Duration(milliseconds: 50));
      FakeCallControl.instance.release(op);
      await settleClient(tester);
      expect(
        sl<SampleAccountState>().displayName,
        'Aigerim Nurlankyzy',
        reason: 'the name is saved trimmed',
      );
      expect(findSnackbarText(_l10n.profileEditorSaved), findsOneWidget);
      // Back on the own profile, reloaded.
      expect(find.byType(DsModalAppBar), findsNothing);
      expect(find.text('Aigerim Nurlankyzy'), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(SampleOwnProfileRemoteDataSource.getOp),
        2,
      );
    });

    testWidgets('a save that answers at once closes the editor without '
        'asking to discard it', (tester) async {
      await _pump(tester, path: OwnProfileTestPaths.host);
      await tester.tap(find.widgetWithText(DsButton, _l10n.accountEditProfile));
      await settleClient(tester);
      await _enterName(tester, 'Aigerim N');

      await tester.tap(_done());
      await settleClient(tester);

      expect(find.byType(DsModalAppBar), findsNothing);
      expect(find.text(_l10n.profileEditDiscardChangesTitle), findsNothing);
      expect(find.text('Aigerim N'), findsOneWidget);
    });

    testWidgets('a failed save tells the failure and keeps the draft', (
      tester,
    ) async {
      await _pump(tester);
      await _enterName(tester, 'Aigerim K');
      FakeCallControl.instance.failNext(
        SampleProfileEditorRemoteDataSource.updateOp,
      );
      await tester.tap(_done());
      await settleClient(tester);
      expect(findSnackbar(), findsOneWidget);
      expect(find.text(_l10n.profileEditorSaved), findsNothing);
      expect(sl<SampleAccountState>().displayName, 'Aigerim');
      expect(
        tester.widget<EditableText>(_nameInput()).controller.text,
        'Aigerim K',
      );
      expect(_doneEnabled(tester), isTrue);
    });
  });

  group('leaving while a save runs', () {
    const op = SampleProfileEditorRemoteDataSource.updateOp;

    Future<void> saveSlowly(WidgetTester tester, String name) async {
      await _pump(tester, path: OwnProfileTestPaths.host);
      await tester.tap(find.widgetWithText(DsButton, _l10n.accountEditProfile));
      await settleClient(tester);
      await _enterName(tester, name);
      FakeCallControl.instance.hold(op);
      await tester.tap(_done());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.binding.handlePopRoute();
    }

    testWidgets('closes the editor; the own profile reloads with the new name '
        'when the save is done', (tester) async {
      await saveSlowly(tester, 'Aigerim K');
      await settleClient(tester);
      expect(find.byType(DsModalAppBar), findsNothing);
      expect(find.text('Aigerim'), findsOneWidget);

      FakeCallControl.instance.release(op);
      await settleClient(tester);

      expect(find.text('Aigerim K'), findsOneWidget);
      expect(findSnackbar(), findsNothing);
    });

    testWidgets('a save that ends while the editor closes keeps the own '
        'profile open', (tester) async {
      await saveSlowly(tester, 'Aigerim K');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.byType(DsModalAppBar), findsOneWidget);

      FakeCallControl.instance.release(op);
      await settleClient(tester);

      expect(find.byType(DsModalAppBar), findsNothing);
      expect(find.text('Aigerim K'), findsOneWidget);
      expect(findSnackbar(), findsNothing);
    });

    testWidgets('a save that fails says nothing', (tester) async {
      await saveSlowly(tester, 'Aigerim K');
      await settleClient(tester);

      FakeCallControl.instance
        ..failNext(op)
        ..release(op);
      await settleClient(tester);

      expect(find.text('Aigerim'), findsOneWidget);
      expect(findSnackbar(), findsNothing);
    });

    testWidgets('the editor opened again keeps its own name', (tester) async {
      await saveSlowly(tester, 'Aigerim K');
      await settleClient(tester);
      await tester.tap(find.widgetWithText(DsButton, _l10n.accountEditProfile));
      await settleClient(tester);
      await _enterName(tester, 'Aigerim N');

      FakeCallControl.instance.release(op);
      await settleClient(tester);

      expect(find.byType(DsModalAppBar), findsOneWidget);
      expect(
        tester.widget<EditableText>(_nameInput()).controller.text,
        'Aigerim N',
      );
      expect(findSnackbar(), findsNothing);

      await tester.tap(_done());
      await settleClient(tester);

      expect(find.byType(DsModalAppBar), findsNothing);
      expect(find.text('Aigerim N'), findsOneWidget);
    });
  });

  group('leaving with unsaved changes', () {
    Future<ClientTestRouter> pumpEditorOnProfile(WidgetTester tester) async {
      final shell = await _pump(tester, path: OwnProfileTestPaths.host);
      await tester.tap(find.widgetWithText(DsButton, _l10n.accountEditProfile));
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
          SampleProfileEditorRemoteDataSource.updateOp,
        ),
        0,
      );
      expect(sl<SampleAccountState>().displayName, 'Aigerim');
      expect(find.text('Aigerim'), findsOneWidget);
    });

    testWidgets('the editor opened again loads and shows the saved name', (
      tester,
    ) async {
      await pumpEditorOnProfile(tester);
      await _enterName(tester, 'Aigerim K');
      await tester.tap(_cancel());
      await settleClient(tester);
      await tester.tap(find.text(_l10n.profileEditDiscardChanges));
      await settleClient(tester);

      await tester.tap(find.widgetWithText(DsButton, _l10n.accountEditProfile));
      // The page's first frame, offstage here; with reduced motion it is seen.
      await tester.pump();
      expect(
        find.text(_l10n.ownProfileLoadingTitle, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byType(DsTextField, skipOffstage: false), findsNothing);
      await settleClient(tester);

      expect(
        tester.widget<EditableText>(_nameInput()).controller.text,
        'Aigerim',
      );
    });

    testWidgets('so does the editor opened again while the page closes', (
      tester,
    ) async {
      await pumpEditorOnProfile(tester);
      await _enterName(tester, 'Aigerim K');
      await tester.tap(_cancel());
      await settleClient(tester);
      await tester.tap(find.text(_l10n.profileEditDiscardChanges));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.widgetWithText(DsButton, _l10n.accountEditProfile));
      await tester.pump();
      expect(
        find.byType(DsModalAppBar, skipOffstage: false),
        findsNWidgets(2),
      );
      await settleClient(tester);

      expect(find.byType(DsModalAppBar), findsOneWidget);
      expect(
        tester.widget<EditableText>(_nameInput()).controller.text,
        'Aigerim',
      );
    });
  });

  group('load states', () {
    testWidgets('offline shows the offline state with Retry, no fields', (
      tester,
    ) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(SampleProfileEditorRemoteDataSource.getOp),
      );
      expect(find.text(_l10n.ownProfileOfflineTitle), findsOneWidget);
      expect(find.byType(DsTextField), findsNothing);
      expect(_doneEnabled(tester), isFalse);
    });

    testWidgets('the first load shows the loading state', (tester) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.hold(SampleProfileEditorRemoteDataSource.getOp),
      );
      expect(find.text(_l10n.ownProfileLoadingTitle), findsOneWidget);
      expect(find.byType(DsTextField), findsNothing);
      FakeCallControl.instance.release(
        SampleProfileEditorRemoteDataSource.getOp,
      );
      await settleClient(tester);
      expect(find.byType(DsTextField), findsOneWidget);
    });
  });

  group('loading shows on the button that started the action', () {
    testWidgets('Done while saving', (tester) async {
      await _pump(tester);
      await _enterName(tester, 'Aigerim K');
      await expectActionLoadsOnItsButton(
        tester,
        button: _done(),
        operation: SampleProfileEditorRemoteDataSource.updateOp,
      );
    });

    testWidgets('Done while saving, the save fails', (tester) async {
      await _pump(tester);
      await _enterName(tester, 'Aigerim K');
      await expectActionLoadsOnItsButton(
        tester,
        button: _done(),
        operation: SampleProfileEditorRemoteDataSource.updateOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
    });

    testWidgets('Retry of the first load', (tester) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(SampleProfileEditorRemoteDataSource.getOp),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: find.widgetWithText(DsButton, _l10n.ownProfileRetry),
        operation: SampleProfileEditorRemoteDataSource.getOp,
      );
      expect(find.byType(DsTextField), findsOneWidget);
    });

    testWidgets('Retry of the first load, failing again', (tester) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(SampleProfileEditorRemoteDataSource.getOp),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: find.widgetWithText(DsButton, _l10n.ownProfileRetry),
        operation: SampleProfileEditorRemoteDataSource.getOp,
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
      sl<SampleAccountState>().displayName =
          'Aliya-Gulnara Zhaksylykova-Bekmuratkyz';
      await layout.pump(
        tester,
        routes: _routes,
        path: OwnProfileTestPaths.editor,
        wrap: (app) => ProfileEditorHost(child: app),
      );
      expect(find.byType(DsTextField), findsOneWidget);
    });
  });
}
