import 'dart:ui' show SemanticsValidationResult, Tristate;

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/ds_options_panel.dart';
import 'package:design_system/src/common/inputs/internal/ds_picker_row.dart';
import 'package:design_system/src/common/overlays/internal/ds_popover_layout.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/selection_harness.dart';

const _options = [
  DsSelectOption(value: 'hike', label: 'Hiking'),
  DsSelectOption(value: 'board', label: 'Board games'),
  DsSelectOption(value: 'run', label: 'Running'),
  DsSelectOption(value: 'cinema', label: 'Cinema'),
];

final List<DsSelectOption<String>> _forty = [
  for (var i = 1; i <= 40; i++)
    DsSelectOption(value: 'o$i', label: 'Option $i'),
];

Widget _select(
  List<String?> changes, {
  List<DsSelectOption<String>> options = _options,
  DsFieldInputMode mode = DsFieldInputMode.picker,
  String? emptyText,
  String? value,
  bool clearable = false,
}) => SelectionHost<String?>(
  initial: value,
  changes: changes,
  builder: (value, onChanged) => DsSelectField<String>(
    label: 'Category',
    options: options,
    value: value,
    onChanged: onChanged,
    inputMode: mode,
    placeholder: 'Not selected',
    emptyText: emptyText,
    clearable: clearable,
  ),
);

/// Records screen-reader announcements.
List<String> _announcements(WidgetTester tester) {
  final announcements = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger
    ..setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final data = (message as Map)['data'] as Map;
        if (data['message'] is String) {
          announcements.add(data['message'] as String);
        }
      },
    );
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return announcements;
}

/// A caller that searches remotely: "load" is loading, "fail" an error,
/// anything else filters the options.
class _RemoteCombobox extends StatefulWidget {
  const _RemoteCombobox({required this.mode, required this.queries});

  final DsFieldInputMode mode;
  final List<String> queries;

  @override
  State<_RemoteCombobox> createState() => _RemoteComboboxState();
}

class _RemoteComboboxState extends State<_RemoteCombobox> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final status = switch (_query) {
      'load' => DsComboboxStatus.loading,
      'fail' => DsComboboxStatus.error,
      _ => DsComboboxStatus.results,
    };
    return DsCombobox<String>(
      label: 'Category',
      inputMode: widget.mode,
      options: [
        for (final option in _options)
          if (option.label.toLowerCase().contains(_query)) option,
      ],
      status: status,
      onQueryChanged: (query) {
        widget.queries.add(query);
        setState(() => _query = query);
      },
      placeholder: 'Not selected',
      searchPlaceholder: 'Search',
      loadingText: 'Searching…',
      emptyText: 'Nothing found',
      failureText: "Couldn't load",
    );
  }
}

Future<void> _typeInSearchBar(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(DsSearchBar),
      matching: find.byType(EditableText),
    ),
    text,
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  usePackageAssets();

  group('long lists scroll', () {
    testWidgets('editable dropdown: ↑ highlights the last row in view', (
      tester,
    ) async {
      final changes = <String?>[];
      await pumpSelection(
        tester,
        _select(changes, options: _forty, mode: DsFieldInputMode.editable),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Option 40')).bottom, lessThan(900));
      await tester.tap(find.text('Option 40'));
      await tester.pumpAndSettle();
      expect(changes, ['o40']);
    });

    for (final width in [390.0, 1280.0]) {
      testWidgets('picker list at $width scrolls to the last option', (
        tester,
      ) async {
        final changes = <String?>[];
        await pumpSelection(
          tester,
          _select(changes, options: _forty),
          width: width,
        );
        await tester.tap(find.text('Not selected'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Option 40'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Option 40'));
        await tester.pumpAndSettle();
        expect(changes, ['o40']);
      });
    }
  });

  group('empty options', () {
    testWidgets('with emptyText the list opens and says so', (tester) async {
      await pumpSelection(
        tester,
        _select([], options: const [], emptyText: 'No categories yet'),
      );
      await tester.tap(find.text('Not selected'));
      await tester.pumpAndSettle();
      expect(find.text('No categories yet'), findsOneWidget);
    });

    testWidgets('without emptyText the row cannot expand', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSelection(tester, _select([], options: const []));
      expect(find.byType(DsIcon), findsNothing);
      final data = tester
          .getSemantics(find.byType(FocusableActionDetector))
          .getSemanticsData();
      expect(data.flagsCollection.isExpanded, Tristate.none);
      await tester.tap(find.text('Not selected'));
      await tester.pumpAndSettle();
      expect(find.byType(DsBottomSheet<String>), findsNothing);
      handle.dispose();
    });

    test('a searchable list needs an emptyText', () {
      expect(
        () => DsOptionsPanel<String>(
          source: ValueNotifier((
            options: _options,
            selected: const <String>[],
            status: null,
            statusText: null,
          )),
          multiple: false,
          sheet: false,
          searchPlaceholder: 'Search',
        ),
        throwsAssertionError,
      );
    });
  });

  group('Combobox Picker with a remote search', () {
    for (final width in [390.0, 1280.0]) {
      testWidgets('at $width: query reported, loading, error, results', (
        tester,
      ) async {
        final queries = <String>[];
        await pumpSelection(
          tester,
          _RemoteCombobox(mode: DsFieldInputMode.picker, queries: queries),
          width: width,
        );
        await tester.tap(find.byType(DsPickerRow));
        await tester.pumpAndSettle();
        await _typeInSearchBar(tester, 'load');
        expect(queries.last, 'load');
        expect(find.text('Searching…'), findsOneWidget);
        await _typeInSearchBar(tester, 'fail');
        expect(find.text("Couldn't load"), findsOneWidget);
        await _typeInSearchBar(tester, 'run');
        expect(find.text('Running'), findsOneWidget);
        expect(find.text('Hiking'), findsNothing);
      });
    }
  });

  group('Suggest field', () {
    testWidgets('a chosen label without a typed query is not "no results"', (
      tester,
    ) async {
      await pumpSelection(
        tester,
        const DsCombobox<String>(
          label: 'Category',
          options: [],
          value: 'hike',
          valueLabel: 'Hiking',
          emptyText: 'Nothing found',
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(find.text('Nothing found'), findsNothing);
    });

    testWidgets('read-only ignores ↓; ↑ opens a closed list', (tester) async {
      await pumpSelection(
        tester,
        const DsSelectField<String>(
          label: 'Category',
          options: _options,
          value: 'hike',
          inputMode: DsFieldInputMode.editable,
          availability: DsFieldAvailability.readOnly,
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(find.text('Board games'), findsNothing);

      await pumpSelection(
        tester,
        _select([], mode: DsFieldInputMode.editable),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Board games'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(find.text('Board games'), findsOneWidget);
    });

    testWidgets('the count is announced again when the list reopens', (
      tester,
    ) async {
      final announcements = _announcements(tester);
      await pumpSelection(
        tester,
        _select([], mode: DsFieldInputMode.editable),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(
        announcements.where((message) => message == '4 results'),
        hasLength(2),
      );
    });

    testWidgets('Combobox shows its success text', (tester) async {
      await pumpSelection(
        tester,
        const DsCombobox<String>(
          label: 'Category',
          options: _options,
          value: 'hike',
          successText: 'Saved',
        ),
      );
      expect(find.text('Saved'), findsOneWidget);
    });
  });

  group('Picker row', () {
    testWidgets('120 wide: the pill goes under the label', (tester) async {
      await pumpSelection(tester, _select([], value: 'board'), width: 152);
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('Board games')).dy,
        greaterThan(tester.getBottomLeft(find.text('Category')).dy),
      );
    });

    testWidgets('clearable: the clear button reports null', (tester) async {
      final changes = <String?>[];
      await pumpSelection(
        tester,
        _select(changes, value: 'hike', clearable: true),
      );
      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();
      expect(changes, [null]);
      expect(find.bySemanticsLabel('Clear'), findsNothing);
    });
  });

  group('MultiSelect', () {
    Widget multi(
      List<List<String>> changes, {
      List<String> values = const [],
      ValueNotifier<List<String>>? external,
    }) => SelectionHost<List<String>>(
      initial: values,
      changes: changes,
      value: external,
      builder: (value, onChanged) => DsMultiSelect<String>(
        label: 'Interests',
        options: _options,
        values: value,
        onChanged: onChanged,
        addLabel: 'Add',
        doneLabel: 'Done',
      ),
    );

    testWidgets('values outside the options survive removal and toggles', (
      tester,
    ) async {
      final changes = <List<String>>[];
      await pumpSelection(tester, multi(changes, values: ['ghost', 'hike']));
      // The unknown value has a chip of its own.
      expect(find.widgetWithText(DsInputChip, 'ghost'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Remove Hiking'));
      await tester.pumpAndSettle();
      expect(changes.last, ['ghost']);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Running'));
      await tester.pumpAndSettle();
      expect(changes.last, ['ghost', 'run']);
    });

    testWidgets('a value outside the options is shown and removable', (
      tester,
    ) async {
      final changes = <List<String>>[];
      await pumpSelection(tester, multi(changes, values: ['ghost', 'hike']));
      final chips = tester.widgetList<DsInputChip>(
        find.byType(DsInputChip),
      );
      expect([for (final chip in chips) chip.label], ['Hiking', 'ghost']);
      await tester.tap(find.bySemanticsLabel('Remove ghost'));
      await tester.pumpAndSettle();
      expect(changes.last, ['hike']);
    });

    testWidgets('the open list follows the caller', (tester) async {
      final external = ValueNotifier<List<String>>(const []);
      addTearDown(external.dispose);
      await pumpSelection(tester, multi([], external: external), width: 1280);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      external.value = ['board'];
      await tester.pumpAndSettle();
      final board = tester.widget<DsCheckbox>(
        find.widgetWithText(DsCheckbox, 'Board games'),
      );
      expect(board.selection, DsCheckboxSelection.checked);
    });

    testWidgets('without onChanged: no Add, no remove', (tester) async {
      await pumpSelection(
        tester,
        const DsMultiSelect<String>(
          label: 'Interests',
          options: _options,
          values: ['hike'],
          addLabel: 'Add',
          doneLabel: 'Done',
        ),
      );
      expect(find.byType(DsAssistChip), findsNothing);
      expect(
        tester.widget<DsInputChip>(find.byType(DsInputChip)).onRemoved,
        isNull,
      );
    });

    testWidgets('success text, invalid semantics, focus node and autofocus', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpSelection(
        tester,
        DsMultiSelect<String>(
          label: 'Interests',
          options: _options,
          values: const [],
          onChanged: (_) {},
          addLabel: 'Add',
          doneLabel: 'Done',
          successText: 'Saved',
          focusNode: focus,
          autofocus: true,
        ),
      );
      expect(find.text('Saved'), findsOneWidget);
      expect(focus.hasFocus, isTrue);

      await pumpSelection(
        tester,
        DsMultiSelect<String>(
          label: 'Interests',
          options: _options,
          values: const [],
          onChanged: (_) {},
          addLabel: 'Add',
          doneLabel: 'Done',
          errorText: 'Choose one',
        ),
      );
      final data = tester
          .getSemantics(find.bySemanticsLabel('Interests'))
          .getSemanticsData();
      expect(data.validationResult, SemanticsValidationResult.invalid);
      handle.dispose();
    });
  });

  group('DsPopoverLayout.alignEnd', () {
    const surfaceKey = Key('surface');

    Future<Offset> place(
      WidgetTester tester, {
      required Rect anchor,
      bool alignEnd = true,
      TextDirection direction = TextDirection.ltr,
      DsPopoverPlacement placement = DsPopoverPlacement.bottom,
    }) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 1000,
              height: 600,
              child: CustomMultiChildLayout(
                delegate: DsPopoverLayout(
                  anchor: anchor,
                  bounds: const Rect.fromLTWH(8, 8, 984, 584),
                  placement: placement,
                  textDirection: direction,
                  arrow: false,
                  gap: 4,
                  alignEnd: alignEnd,
                ),
                children: [
                  LayoutId(
                    id: DsPopoverSlot.surface,
                    child: const SizedBox(
                      key: surfaceKey,
                      width: 280,
                      height: 100,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      return tester.getTopLeft(find.byKey(surfaceKey));
    }

    const anchor = Rect.fromLTWH(500, 100, 100, 40);

    testWidgets('LTR: end edges meet; RTL: start edges', (tester) async {
      expect(await place(tester, anchor: anchor), const Offset(320, 144));
      expect(
        await place(tester, anchor: anchor, direction: TextDirection.rtl),
        const Offset(500, 144),
      );
    });

    testWidgets('clamped to the bounds near an edge', (tester) async {
      expect(
        await place(tester, anchor: const Rect.fromLTWH(20, 100, 100, 40)),
        const Offset(8, 144),
      );
    });

    testWidgets('ignored for start / end placements', (tester) async {
      final aligned = await place(
        tester,
        anchor: anchor,
        placement: DsPopoverPlacement.end,
      );
      final centred = await place(
        tester,
        anchor: anchor,
        alignEnd: false,
        placement: DsPopoverPlacement.end,
      );
      expect(aligned, centred);
    });
  });
}
