import 'package:flutter_test/flutter_test.dart';

/// The time between the two taps of a double tap (about 80 ms), frame by
/// frame as on a device: the navigator absorbs pointers for the one frame of
/// a push, so a single long pump would hide a tap that reaches the route the
/// first tap opened.
Future<void> pumpBetweenTaps(WidgetTester tester) async {
  for (var frame = 0; frame < 5; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}
