import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';

/// The bottom bar item labelled [label].
Finder mainTabItem(String label) =>
    find.widgetWithText(DsNavigationItem, label);

/// Every item of the bottom bar, left to right.
Finder get mainTabItems => find.byType(DsNavigationItem);

/// The ⊕ action of the bottom bar.
Finder get createAction => find.byType(DsCreateDestination);

/// Taps [target] on its upper part. The debug build of the app floats an
/// "Open Talker" button over the bottom end of the bar; a person taps the icon,
/// not that corner, so the tap goes to the icon row.
Future<void> tapOnIcon(WidgetTester tester, Finder target) async {
  final box = tester.getRect(target);
  await tester.tapAt(Offset(box.center.dx, box.top + 12));
  await settleApp(tester);
}

/// Taps the tab labelled [label].
Future<void> tapMainTab(WidgetTester tester, String label) =>
    tapOnIcon(tester, mainTabItem(label));

/// Taps ⊕.
Future<void> tapCreate(WidgetTester tester) => tapOnIcon(tester, createAction);

/// Scrolls [target] into view and taps it, the way a person does with a
/// button below the fold. The debug build of the app floats an "Open Talker"
/// button over the bottom end of the screen; when it covers the middle of the
/// target, the tap goes to the target's start instead.
Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  await tapClearOfDock(tester, target);
}

/// Taps [target]. The debug build of the app floats an "Open Talker" button
/// over the bottom end of the screen, in front of whatever sits there (the
/// last button of a sheet, the end of a scroll view). When it is in the way
/// of the target's touch area the button of the target is pressed through its
/// `onPressed`, which is what the tap would have called; otherwise it is a
/// real tap.
Future<void> tapClearOfDock(WidgetTester tester, Finder target) async {
  final rect = tester.getRect(target);
  final dock = find.byWidgetPredicate(
    (widget) => widget is DsButton && widget.label.contains('Talker'),
  );
  final covered =
      dock.evaluate().isNotEmpty &&
      tester.getRect(dock).overlaps(rect.inflate(16));
  final isButton = target.evaluate().first.widget is DsButton;
  final button = isButton
      ? target
      : find.ancestor(of: target, matching: find.byType(DsButton));
  if (covered && button.evaluate().isNotEmpty) {
    tester.widget<DsButton>(button.first).onPressed?.call();
  } else {
    await tester.tapAt(rect.center);
  }
  await settleApp(tester);
}

/// Taps the button [label] of the alert that is open.
Future<void> tapAlertAction(WidgetTester tester, String label) =>
    tapClearOfDock(tester, alertAction(label));

/// The button [label] of the alert (dialog or bottom sheet) that is open.
Finder alertAction(String label) => find.descendant(
  of: find.byWidgetPredicate((widget) => widget is DsBottomSheet),
  matching: find.text(label),
);
