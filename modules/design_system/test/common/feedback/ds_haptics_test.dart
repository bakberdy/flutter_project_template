import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../inputs/support/input_harness.dart';

void main() {
  late List<String> haptics;

  setUp(() {
    haptics = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String);
          }
          return null;
        });
  });

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );

  const click = 'HapticFeedbackType.selectionClick';

  testWidgets('a checkbox, a switch and chips click on a change', (
    tester,
  ) async {
    await pumpField(
      tester,
      Column(
        children: [
          DsCheckbox(
            label: 'Checkbox',
            selection: DsCheckboxSelection.unchecked,
            onChanged: (_) {},
          ),
          DsSwitch(label: 'Switch', selected: false, onChanged: (_) {}),
          DsFilterChip(label: 'Filter', selected: false, onSelected: (_) {}),
          DsChoiceChip(label: 'Choice', selected: false, onSelected: () {}),
        ],
      ),
    );
    for (final label in ['Checkbox', 'Switch', 'Filter', 'Choice']) {
      await tester.tap(find.text(label));
      await tester.pump();
    }
    expect(haptics, [click, click, click, click]);
  });

  testWidgets('a segment clicks only when the selection changes', (
    tester,
  ) async {
    await pumpField(
      tester,
      DsSegmentedControl(
        segments: const [
          DsSegment(label: 'Day'),
          DsSegment(label: 'Week'),
        ],
        selectedIndex: 0,
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('Day'));
    await tester.pump();
    expect(haptics, isEmpty);
    await tester.tap(find.text('Week'));
    await tester.pump();
    expect(haptics, [click]);
  });

  testWidgets('a disabled control gives no feedback', (tester) async {
    await pumpField(
      tester,
      DsSwitch(
        label: 'Switch',
        selected: false,
        availability: DsFieldAvailability.disabled,
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('Switch'));
    await tester.pump();
    expect(haptics, isEmpty);
  });
}
