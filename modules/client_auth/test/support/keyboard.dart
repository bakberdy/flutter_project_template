import 'package:flutter_test/flutter_test.dart';

/// Opens a keyboard of [height] logical pixels, as the platform reports it.
Future<void> openKeyboard(WidgetTester tester, {double height = 300}) async {
  tester.view.viewInsets = FakeViewPadding(
    bottom: height * tester.view.devicePixelRatio,
  );
  addTearDown(tester.view.resetViewInsets);
  await tester.pump();
  // The focused field scrolls into view.
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

/// The distance from the bottom of [finder] to the top of the keyboard;
/// negative when the keyboard covers it.
double gapAboveKeyboard(WidgetTester tester, Finder finder) {
  final view = tester.view;
  final keyboardTop =
      (view.physicalSize.height - view.viewInsets.bottom) /
      view.devicePixelRatio;
  return keyboardTop - tester.getBottomLeft(finder).dy;
}
