// The sample switches live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/sample/sample_behavior.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/testing/loading_button_expectations.dart';
import 'package:client_test_support/src/testing/operation_calls.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The loading-button rule for an action of the whole app (the real `App`),
/// where a request reaches its fake after the stores of the app answered on
/// the real clock, so every wait is `settleApp`, and a tap goes through
/// `tapClearOfDock` (the debug dock covers the bottom end of the screen).
///
/// The same checks as `expectActionLoadsOnItsButton`: one request; this
/// button alone loads (label hidden, spinner in its place, same size); no
/// other progress or overlay; a second tap sends nothing; the button is
/// normal again after the answer (success or [failWith]).
Future<void> expectAppActionLoadsOnItsButton(
  WidgetTester tester, {
  required Finder button,
  required String operation,
  ({int statusCode, String errorCode})? failWith,
  SampleBehavior? sample,
}) async {
  final calls = OperationCalls(sample);
  expect(button, findsOneWidget, reason: 'the action button of $operation');
  expect(
    isLoadingAction(tester.widget(button)),
    isFalse,
    reason: 'the button is idle before the tap',
  );
  final sizeBefore = tester.getSize(button);
  final progressBefore = findProgressWidgets().evaluate().length;
  final sentBefore = calls.calls(operation);

  calls.hold(operation);
  if (failWith != null) {
    calls.failNext(
      operation,
      statusCode: failWith.statusCode,
      errorCode: failWith.errorCode,
    );
  }
  await tapClearOfDock(tester, button);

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
  expect(tester.getSize(button), sizeBefore, reason: 'the size is kept');
  expect(
    findLoadingActions(),
    findsOneWidget,
    reason: 'no other button shows the loading state for $operation',
  );
  expect(
    findProgressWidgets().evaluate().length,
    progressBefore + 1,
    reason: 'only the spinner of the button is new (no separate progress)',
  );

  await tapClearOfDock(tester, button);
  expect(
    calls.calls(operation),
    sentBefore + 1,
    reason: 'a second tap while loading sends no second request',
  );

  calls.release(operation);
  await settleApp(tester, seconds: 3);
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
