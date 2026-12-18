import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/selection/internal/ds_radio_indicator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'selection_harness.dart';

/// A group of radios `0 … count - 1` that keeps its own value.
class _Group extends StatefulWidget {
  const _Group({
    required this.name,
    this.initial,
    this.count = 3,
    this.availability = const {},
    this.horizontal = false,
  });

  final String name;
  final int? initial;
  final int count;
  final Map<int, DsFieldAvailability> availability;
  final bool horizontal;

  @override
  State<_Group> createState() => _GroupState();
}

class _GroupState extends State<_Group> {
  late int? value = widget.initial;

  @override
  Widget build(BuildContext context) {
    final radios = [
      for (var i = 0; i < widget.count; i++)
        DsRadio<int>(
          value: i,
          // Horizontal radios have no label, so they hug their target.
          label: widget.horizontal ? null : '${widget.name} $i',
          semanticLabel: '${widget.name} $i',
          availability: widget.availability[i] ?? DsFieldAvailability.enabled,
        ),
    ];
    return DsRadioGroup<int>(
      groupValue: value,
      semanticLabel: widget.name,
      onChanged: (next) => setState(() => value = next),
      child: widget.horizontal
          ? Row(mainAxisSize: MainAxisSize.min, children: radios)
          : Column(mainAxisSize: MainAxisSize.min, children: radios),
    );
  }
}

int? valueOf(WidgetTester tester, String name) => tester
    .state<_GroupState>(
      find.byWidgetPredicate(
        (widget) => widget is _Group && widget.name == name,
      ),
    )
    .value;

/// The name of the radio that has primary focus, or null.
String? focusedRadio(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus?.context;
  final radio = focused?.findAncestorWidgetOfExactType<DsRadio<int>>();
  return radio?.label ?? radio?.semanticLabel;
}

Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

void main() {
  testWidgets('an unselected radio selects; a selected one stays', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final calls = Calls<String>();
    await pumpAction(
      tester,
      DsRadioGroup<String>(
        groupValue: 'a',
        onChanged: calls.add,
        semanticLabel: 'Sort',
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DsRadio<String>(value: 'a', label: 'A'),
            DsRadio<String>(value: 'b', label: 'B'),
          ],
        ),
      ),
    );
    await tester.tap(find.text('A'));
    await tester.tap(find.text('B'));
    expect(calls.values, ['b']);
    expect(
      tester.getSemantics(selectionControl.first),
      isSemantics(
        label: 'A',
        isInMutuallyExclusiveGroup: true,
        hasCheckedState: true,
        isChecked: true,
      ),
    );
    expect(
      tester.getSemantics(
        find
            .descendant(
              of: find.byType(DsRadioGroup<String>),
              matching: find.byType(Semantics),
            )
            .first,
      ),
      isSemantics(label: 'Sort'),
    );
    expect(
      tester.getSize(find.byType(DsRadioIndicator).first),
      const Size.square(24),
    );
    handle.dispose();
  });

  testWidgets('arrows wrap at both ends and skip read-only and disabled', (
    tester,
  ) async {
    await pumpAction(
      tester,
      const _Group(
        name: 'G',
        initial: 0,
        count: 4,
        availability: {
          1: DsFieldAvailability.readOnly,
          2: DsFieldAvailability.disabled,
        },
      ),
    );
    await key(tester, LogicalKeyboardKey.tab);
    expect(focusedRadio(tester), 'G 0');
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect((valueOf(tester, 'G'), focusedRadio(tester)), (3, 'G 3'));
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect((valueOf(tester, 'G'), focusedRadio(tester)), (0, 'G 0'));
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect((valueOf(tester, 'G'), focusedRadio(tester)), (3, 'G 3'));
  });

  testWidgets('two groups side by side stay apart; a TextField between them '
      'never takes focus from the arrows', (tester) async {
    final field = FocusNode();
    addTearDown(field.dispose);
    await pumpAction(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _Group(name: 'A', initial: 0),
          TextField(focusNode: field),
          const _Group(name: 'B', initial: 0),
        ],
      ),
    );
    await key(tester, LogicalKeyboardKey.tab);
    expect(focusedRadio(tester), 'A 0');
    for (var i = 0; i < 4; i++) {
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(field.hasFocus, isFalse);
    }
    expect(valueOf(tester, 'A'), 1, reason: '4 steps through 3 radios');
    expect(valueOf(tester, 'B'), 0, reason: 'the other group is untouched');
    expect(focusedRadio(tester), 'A 1');
  });

  testWidgets('each group is one Tab stop: the selected radio, otherwise '
      'the first enabled one', (tester) async {
    final field = FocusNode();
    addTearDown(field.dispose);
    await pumpAction(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _Group(name: 'A', initial: 2),
          TextField(focusNode: field),
          const _Group(
            name: 'B',
            availability: {0: DsFieldAvailability.disabled},
          ),
        ],
      ),
    );
    await key(tester, LogicalKeyboardKey.tab);
    expect(focusedRadio(tester), 'A 2');
    await key(tester, LogicalKeyboardKey.tab);
    expect(field.hasFocus, isTrue);
    await key(tester, LogicalKeyboardKey.tab);
    expect(focusedRadio(tester), 'B 1');
  });

  testWidgets('Left and Right are mirrored in RTL', (tester) async {
    await pumpAction(
      tester,
      const Directionality(
        textDirection: TextDirection.rtl,
        child: _Group(name: 'R', initial: 0, horizontal: true),
      ),
    );
    await key(tester, LogicalKeyboardKey.tab);
    expect(focusedRadio(tester), 'R 0');
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect((valueOf(tester, 'R'), focusedRadio(tester)), (1, 'R 1'));
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect((valueOf(tester, 'R'), focusedRadio(tester)), (0, 'R 0'));
  });

  for (final availability in [
    DsFieldAvailability.readOnly,
    DsFieldAvailability.disabled,
  ]) {
    testWidgets('${availability.name} radio ignores taps and keys', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final calls = Calls<int>();
      await pumpAction(
        tester,
        DsRadioGroup<int>(
          groupValue: 0,
          onChanged: calls.add,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DsRadio<int>(
                value: 0,
                availability: DsFieldAvailability.disabled,
                label: 'Zero',
              ),
              DsRadio<int>(
                value: 1,
                availability: availability,
                label: 'One',
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('One'));
      await key(tester, LogicalKeyboardKey.tab);
      await key(tester, LogicalKeyboardKey.space);
      expect(calls.values, isEmpty);
      final readOnly = availability.isReadOnly;
      expect(
        tester.getSemantics(selectionControl.last),
        isSemantics(
          isReadOnly: readOnly,
          isEnabled: readOnly,
          hasEnabledState: true,
          isFocusable: readOnly,
          isChecked: false,
        ),
      );
      handle.dispose();
    });
  }

  testWidgets('a radio outside a group fails', (tester) async {
    await pumpAction(tester, const DsRadio<int>(value: 0, label: 'A'));
    expect(tester.takeException(), isNotNull);
  });
}
