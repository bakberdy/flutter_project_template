// The loading-button rule on the confirm button of "Delete account": the
// button that sends the request alone shows the loading state, a second tap
// sends nothing, nothing else spins.
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  for (final failWith in [
    null,
    (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
  ]) {
    testWidgets('the confirm button, a deletion that '
        '${failWith == null ? 'succeeds' : 'fails'}', (tester) async {
      final env = await ClientFakeEnvironment.create(
        viewer: const ClientViewer.signedIn(),
      );
      addTearDown(env.dispose);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.deleteAccountFor(),
      );
      final l10n = await loadProfileL10n(const Locale('en'));
      // The page button only opens the confirmation: it has no request of
      // its own to show.
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is DsButton && widget.tone == DsActionTone.destructive,
        ),
      );
      await settleClient(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: find.descendant(
          of: find.byWidgetPredicate((widget) => widget is DsBottomSheet),
          matching: find.widgetWithText(DsButton, l10n.deleteAccountConfirm),
        ),
        operation: SampleAccountDeletionRemoteDataSource.requestOp,
        failWith: failWith,
      );
    });
  }

  for (final failWith in [
    null,
    (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
  ]) {
    testWidgets('Retry of the preview, a load that '
        '${failWith == null ? 'succeeds' : 'fails'}', (tester) async {
      final env = await ClientFakeEnvironment.create(
        viewer: const ClientViewer.signedIn(),
      );
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(
        SampleAccountDeletionRemoteDataSource.previewOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.deleteAccountFor(),
      );
      final l10n = await loadProfileL10n(const Locale('en'));
      await expectActionLoadsOnItsButton(
        tester,
        button: find.widgetWithText(DsButton, l10n.sessionsRetry),
        operation: SampleAccountDeletionRemoteDataSource.previewOp,
        failWith: failWith,
      );
    });
  }
}
