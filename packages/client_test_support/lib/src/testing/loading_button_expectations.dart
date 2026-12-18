// The sample switches live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/sample/sample_behavior.dart';
import 'package:client_test_support/src/testing/operation_calls.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Whether [widget] is a design-system action that is in its loading state:
/// a button, an icon button, a split button, a settings row (the accessory
/// spinner of a toggle that saves), a code input that verifies, an avatar
/// that uploads, a search bar that searches or a pagination that loads.
bool isLoadingAction(Widget widget) => switch (widget) {
  DsButton(:final loading) => loading,
  DsIconButton(:final loading) => loading,
  DsSplitButton(:final loading) => loading,
  DsSettingsRow(:final loading) => loading,
  DsOtpInput(:final loading) => loading,
  DsAvatar(:final loading) => loading,
  DsSearchBar(:final loading) => loading,
  DsPagination(:final loading) => loading,
  _ => false,
};

/// Every design-system action that shows its loading state. Floating
/// actions, the Apple and Google buttons and toggle icon buttons have no
/// loading state; the dialog, sheet and bottom-bar actions
/// (`DsOverlayAction`, `DsBottomAction`) and `DsStateView`'s action
/// are built from [DsButton], so they are found as one.
Finder findLoadingActions() => find.byWidgetPredicate(isLoadingAction);

/// The progress widgets a screen could show next to (and so duplicate) the
/// loading state of a button: bars, spinners (also the pull-to-refresh
/// one), skeletons and the loading gallery.
Finder findProgressWidgets() => find.byWidgetPredicate(
  (widget) =>
      widget is ProgressIndicator ||
      widget is DsProgress ||
      widget is DsSkeleton ||
      widget is DsSkeletonBone ||
      (widget is DsGallery && widget.status == DsGalleryStatus.loading),
);

int _progressOutside(Finder button) {
  final inside = find
      .descendant(of: button, matching: findProgressWidgets())
      .evaluate()
      .toSet();
  return findProgressWidgets()
      .evaluate()
      .where((element) => !inside.contains(element))
      .length;
}

/// Pumps long enough for a released call to reach the screen. Timed pumps:
/// a snackbar or a spinner never lets `pumpAndSettle` finish.
Future<void> settleClient(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pins the project rule "the progress of an action shows as the loading
/// state of the button that started it, and nowhere else".
///
/// Holds [operation] of the fake (or of [sample], a sample data source's
/// switches), taps [button] and checks, while the
/// request is in flight, that:
/// - one request was sent;
/// - [button], and no other action, shows the loading state: the label is
///   kept in layout but hidden, the spinner is in its place and the size
///   did not change;
/// - no bar, spinner, skeleton or overlay appeared anywhere else;
/// - a second tap sends no second request.
///
/// Then lets the call answer (failing with [failWith] when given) and
/// checks that the button, if it is still on the screen, is back to normal.
/// Call it once for success and once with [failWith] for every action.
///
/// [button] must find exactly one loading-capable action (see
/// [isLoadingAction]), before and during the request.
Future<void> expectActionLoadsOnItsButton(
  WidgetTester tester, {
  required Finder button,
  required String operation,
  ({int statusCode, String errorCode})? failWith,
  SampleBehavior? sample,
  Future<void> Function(WidgetTester tester) settle = settleClient,
}) async {
  final calls = OperationCalls(sample);
  expect(button, findsOneWidget, reason: 'the action button of $operation');
  expect(
    isLoadingAction(tester.widget(button)),
    isFalse,
    reason: 'the button is idle before the tap',
  );
  final sizeBefore = tester.getSize(button);
  final progressBefore = _progressOutside(button);
  final barriersBefore = find.byType(ModalBarrier).evaluate().length;
  final sentBefore = calls.calls(operation);

  calls.hold(operation);
  if (failWith != null) {
    calls.failNext(
      operation,
      statusCode: failWith.statusCode,
      errorCode: failWith.errorCode,
    );
  }
  await tester.tap(button);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));

  expect(
    calls.calls(operation),
    sentBefore + 1,
    reason: 'the tap sends one $operation request',
  );
  expect(button, findsOneWidget, reason: 'the button stays while loading');
  expect(
    isLoadingAction(tester.widget(button)),
    isTrue,
    reason: 'the button that started $operation shows the loading state',
  );
  expect(
    find.descendant(
      of: button,
      matching: find.byType(CircularProgressIndicator),
    ),
    findsOneWidget,
    reason: 'the spinner takes the place of the label',
  );
  expect(
    tester.getSize(button),
    sizeBefore,
    reason: 'the button keeps its size while loading',
  );
  expect(
    findLoadingActions(),
    findsOneWidget,
    reason: 'no other button shows the loading state for $operation',
  );
  expect(
    _progressOutside(button),
    progressBefore,
    reason: 'no separate progress indicator appears for $operation',
  );
  expect(
    find.byType(ModalBarrier).evaluate().length,
    barriersBefore,
    reason: 'no overlay appears for $operation',
  );

  await tester.tap(button, warnIfMissed: false);
  await tester.pump();
  expect(
    calls.calls(operation),
    sentBefore + 1,
    reason: 'a second tap while loading sends no second request',
  );

  calls.release(operation);
  await settle(tester);
  if (button.evaluate().length == 1) {
    expect(
      isLoadingAction(tester.widget(button)),
      isFalse,
      reason:
          'the button returns to normal after '
          '${failWith == null ? 'success' : 'failure'}',
    );
  }
  expect(
    findLoadingActions(),
    findsNothing,
    reason: 'nothing keeps loading after $operation answered',
  );
}
