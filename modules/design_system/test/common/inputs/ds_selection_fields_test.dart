import 'dart:ui' show Tristate;

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/ds_picker_row.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import '../pickers/picker_harness.dart';

const _options = [
  DsSelectOption(value: 'hike', label: 'Hiking'),
  DsSelectOption(value: 'board', label: 'Board games'),
  DsSelectOption(value: 'run', label: 'Running'),
  DsSelectOption(value: 'off', label: 'Closed', enabled: false),
];

/// Holds a field's value so a change shows; records every change.
class _Host<V> extends StatefulWidget {
  const _Host({
    required this.initial,
    required this.changes,
    required this.builder,
  });

  final V initial;
  final List<V> changes;
  final Widget Function(V value, ValueChanged<V> onChanged) builder;

  @override
  State<_Host<V>> createState() => _HostState<V>();
}

class _HostState<V> extends State<_Host<V>> {
  late V _value = widget.initial;

  @override
  Widget build(BuildContext context) => widget.builder(_value, (value) {
    widget.changes.add(value);
    setState(() => _value = value);
  });
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) => pumpPickerApp(
  tester,
  width: width,
  locale: locale,
  textScale: textScale,
  child: Padding(
    key: UniqueKey(),
    padding: const EdgeInsets.all(16),
    child: child,
  ),
);

/// The pill of the only picker row.
ShapeDecoration _pill(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(DsPickerRow),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is ShapeDecoration &&
                (widget.decoration as ShapeDecoration).shape is StadiumBorder,
          ),
        )
        .first,
  );
  return box.decoration as ShapeDecoration;
}

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Scaffold)).dsColors;

Widget _select({
  required List<String?> changes,
  String? value,
  DsFieldInputMode mode = DsFieldInputMode.picker,
  DsFieldAvailability availability = DsFieldAvailability.enabled,
  String? errorText,
  String? helperText,
  bool required = false,
}) => _Host<String?>(
  initial: value,
  changes: changes,
  builder: (value, onChanged) => DsSelectField<String>(
    label: 'Category',
    options: _options,
    value: value,
    onChanged: onChanged,
    inputMode: mode,
    placeholder: 'Not selected',
    helperText: helperText,
    errorText: errorText,
    required: required,
    emptyText: 'Nothing found',
    availability: availability,
  ),
);

void main() {
  usePackageAssets();

  group('Picker row', () {
    testWidgets('Empty shows the placeholder; Filled the value; chevron', (
      tester,
    ) async {
      await _pump(tester, _select(changes: []));
      expect(find.text('Not selected'), findsOneWidget);
      expect(find.byType(DsIcon), findsOneWidget);
      final scheme = _scheme(tester);
      expect(_pill(tester).color, scheme.surfaceContainerHigh);
      expect((_pill(tester).shape as StadiumBorder).side, BorderSide.none);

      await _pump(tester, _select(changes: [], value: 'board'));
      expect(find.text('Board games'), findsOneWidget);
      final text = tester.widget<Text>(find.text('Board games'));
      expect(text.style?.color, scheme.onSurface);
      expect(text.maxLines, 1);
    });

    testWidgets('required, helper and error', (tester) async {
      await _pump(
        tester,
        _select(changes: [], required: true, helperText: 'Pick one'),
      );
      expect(find.text('*'), findsOneWidget);
      expect(find.text('Pick one'), findsOneWidget);

      await _pump(
        tester,
        _select(changes: [], helperText: 'Pick one', errorText: 'Required'),
      );
      expect(find.text('Pick one'), findsNothing);
      expect(find.text('Required'), findsOneWidget);
      final side = (_pill(tester).shape as StadiumBorder).side;
      expect(side.color, _scheme(tester).error);
      expect(side.width, DsSize.strokeDefault);
    });

    testWidgets('Read-only: Surface Container Low, no chevron, opens nothing', (
      tester,
    ) async {
      await _pump(
        tester,
        _select(
          changes: [],
          value: 'hike',
          availability: DsFieldAvailability.readOnly,
        ),
      );
      expect(_pill(tester).color, _scheme(tester).surfaceContainerLow);
      expect(find.byType(DsIcon), findsNothing);
      await tester.tap(find.text('Hiking'));
      await tester.pumpAndSettle();
      expect(find.byType(DsBottomSheet<String>), findsNothing);
    });

    testWidgets('Disabled: 38 % and opens nothing', (tester) async {
      await _pump(
        tester,
        _select(
          changes: [],
          value: 'hike',
          availability: DsFieldAvailability.disabled,
        ),
      );
      final opacity = tester.widget<Opacity>(
        find
            .descendant(
              of: find.byType(DsPickerRow),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(opacity.opacity, DsState.disabledContent);
      await tester.tap(find.text('Hiking'));
      await tester.pumpAndSettle();
      expect(find.byType(DsBottomSheet<String>), findsNothing);
    });

    testWidgets('semantics: button, expanded, label, value, hint, invalid', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _select(changes: [], value: 'hike', errorText: 'Wrong', required: true),
      );
      final data = tester
          .getSemantics(find.byType(FocusableActionDetector))
          .getSemanticsData();
      expect(data.label, 'Category');
      expect(data.value, 'Hiking');
      expect(data.hint, 'Wrong');
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isExpanded, Tristate.isFalse);
      expect(data.validationResult, SemanticsValidationResult.invalid);
      handle.dispose();
    });

    testWidgets('320 wide and text scale 2: no overflow, value ellipsized', (
      tester,
    ) async {
      await _pump(
        tester,
        const DsSelectField<String>(
          label: 'A very long label of a picker row that wraps',
          options: [
            DsSelectOption(
              value: 'x',
              label: 'An option with a very very long label indeed',
            ),
          ],
          value: 'x',
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await _pump(
        tester,
        _select(changes: [], value: 'board'),
        width: 1440,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('SelectField Picker', () {
    testWidgets('below 840: bottom sheet, current value selected, choose', (
      tester,
    ) async {
      final changes = <String?>[];
      await _pump(tester, _select(changes: changes, value: 'hike'));
      await tester.tap(find.text('Hiking'));
      await tester.pumpAndSettle();
      expect(find.byType(DsBottomSheet<String>), findsOneWidget);
      final selected = tester.widget<DsSettingsRow>(
        find.widgetWithText(DsSettingsRow, 'Hiking'),
      );
      expect(selected.selected, isTrue);
      await tester.tap(find.text('Running'));
      await tester.pumpAndSettle();
      expect(changes, ['run']);
      expect(find.byType(DsBottomSheet<String>), findsNothing);
      expect(find.text('Running'), findsOneWidget);
    });

    testWidgets('from 840: popover lists options; choose closes it', (
      tester,
    ) async {
      final changes = <String?>[];
      await _pump(tester, _select(changes: changes), width: 1280);
      final pill = tester.getRect(find.text('Not selected'));
      final pillRight = tester
          .getRect(
            find
                .descendant(
                  of: find.byType(DsPickerRow),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is DecoratedBox &&
                        widget.decoration is ShapeDecoration,
                  ),
                )
                .first,
          )
          .right;
      await tester.tap(find.text('Not selected'));
      await tester.pumpAndSettle();
      expect(find.byType(DsPopover), findsOneWidget);
      final popover = tester.getRect(find.byType(DsPopover));
      expect(popover.width, DsSize.pickerListWidth);
      expect(popover.top, greaterThan(pill.bottom));
      // The list's end edge is the pill's end edge.
      expect(popover.right, moreOrLessEquals(pillRight, epsilon: 0.5));
      await tester.tap(find.text('Board games'));
      await tester.pumpAndSettle();
      expect(changes, ['board']);
      expect(find.byType(DsPopover), findsNothing);
    });

    testWidgets('disabled option cannot be chosen; Escape keeps the value', (
      tester,
    ) async {
      final changes = <String?>[];
      await _pump(
        tester,
        _select(changes: changes, value: 'hike'),
        width: 1280,
      );
      await tester.tap(find.text('Hiking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Closed'));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(DsPopover), findsNothing);
      expect(changes, isEmpty);
    });

    testWidgets('keyboard: Enter opens; Escape returns focus to the row', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await _pump(
        tester,
        DsSelectField<String>(
          label: 'Category',
          options: _options,
          focusNode: focus,
        ),
        width: 1280,
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(DsPopover), findsOneWidget);
      final row = tester.widget<DsPickerRow>(find.byType(DsPickerRow));
      expect(row.open, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(DsPopover), findsNothing);
      expect(focus.hasPrimaryFocus, isTrue);
    });
  });

  group('SelectField Editable', () {
    testWidgets('typing filters the options; Enter chooses the highlight', (
      tester,
    ) async {
      final changes = <String?>[];
      await _pump(
        tester,
        _select(changes: changes, mode: DsFieldInputMode.editable),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(find.text('Board games'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'run');
      await tester.pumpAndSettle();
      expect(find.text('Board games'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(changes, ['run']);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'Running',
      );
    });

    testWidgets('no match shows the empty text; blur restores the label', (
      tester,
    ) async {
      final changes = <String?>[];
      await _pump(
        tester,
        _select(
          changes: changes,
          value: 'hike',
          mode: DsFieldInputMode.editable,
        ),
      );
      await tester.enterText(find.byType(EditableText), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Nothing found'), findsOneWidget);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(find.text('Nothing found'), findsNothing);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'Hiking',
      );
      expect(changes, isEmpty);
    });

    testWidgets('an exact label chooses; an emptied text clears; Escape', (
      tester,
    ) async {
      final changes = <String?>[];
      await _pump(
        tester,
        _select(
          changes: changes,
          value: 'hike',
          mode: DsFieldInputMode.editable,
        ),
      );
      await tester.enterText(find.byType(EditableText), 'board games');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(changes, ['board']);
      await tester.enterText(find.byType(EditableText), '');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(changes, ['board', null]);
    });

    testWidgets('expanded semantics on the input while the list shows', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _select(changes: [], mode: DsFieldInputMode.editable),
      );
      SemanticsData input() =>
          tester.getSemantics(find.byType(EditableText)).getSemanticsData();
      expect(input().flagsCollection.isExpanded, Tristate.isFalse);
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(input().flagsCollection.isExpanded, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('read-only: no chevron button, no list', (tester) async {
      await _pump(
        tester,
        _select(
          changes: [],
          value: 'hike',
          mode: DsFieldInputMode.editable,
          availability: DsFieldAvailability.readOnly,
        ),
      );
      expect(find.byType(DsIconButton), findsNothing);
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(find.text('Board games'), findsNothing);
    });
  });

  group('Combobox', () {
    Widget combobox({
      required List<String> queries,
      required List<String?> changes,
      DsComboboxStatus status = DsComboboxStatus.results,
      List<DsSelectOption<String>> options = _options,
      DsFieldInputMode mode = DsFieldInputMode.editable,
    }) => _Host<String?>(
      initial: null,
      changes: changes,
      builder: (value, onChanged) => DsCombobox<String>(
        label: 'Category',
        options: options,
        value: value,
        onChanged: onChanged,
        // Picker without a remote search filters locally.
        onQueryChanged: mode == DsFieldInputMode.editable ? queries.add : null,
        status: status,
        inputMode: mode,
        placeholder: 'Find a category',
        searchPlaceholder: 'Search',
        loadingText: 'Searching…',
        emptyText: 'Nothing found',
        failureText: "Couldn't load",
      ),
    );

    testWidgets('reports the query; shows loading, error and empty', (
      tester,
    ) async {
      final queries = <String>[];
      await _pump(tester, combobox(queries: queries, changes: []));
      await tester.enterText(find.byType(EditableText), 'bo');
      await tester.pumpAndSettle();
      expect(queries, ['bo']);

      await _pump(
        tester,
        combobox(
          queries: queries,
          changes: [],
          status: DsComboboxStatus.loading,
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Searching…'), findsOneWidget);

      await _pump(
        tester,
        combobox(
          queries: queries,
          changes: [],
          status: DsComboboxStatus.error,
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't load"), findsOneWidget);
      expect(
        tester.widget<Text>(find.text("Couldn't load")).style?.color,
        _scheme(tester).error,
      );

      await _pump(
        tester,
        combobox(queries: queries, changes: [], options: const []),
      );
      await tester.enterText(find.byType(EditableText), 'zz');
      await tester.pumpAndSettle();
      expect(find.text('Nothing found'), findsOneWidget);
    });

    testWidgets('chooses a result and announces the count', (tester) async {
      final changes = <String?>[];
      final announcements = <String>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
            message,
          ) async {
            final data = (message as Map)['data'] as Map;
            if (data['message'] is String) {
              announcements.add(data['message'] as String);
            }
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<dynamic>(
              SystemChannels.accessibility,
              null,
            ),
      );
      await _pump(tester, combobox(queries: [], changes: changes));
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(announcements, contains('4 results'));
      await tester.tap(find.text('Board games'));
      await tester.pumpAndSettle();
      expect(changes, ['board']);
    });

    testWidgets('Picker: search bar in the list filters the options', (
      tester,
    ) async {
      final changes = <String?>[];
      await _pump(
        tester,
        combobox(
          queries: [],
          changes: changes,
          mode: DsFieldInputMode.picker,
        ),
        width: 1280,
      );
      await tester.tap(find.byType(DsPickerRow));
      await tester.pumpAndSettle();
      expect(find.byType(DsSearchBar), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byType(DsSearchBar),
          matching: find.byType(EditableText),
        ),
        'run',
      );
      await tester.pumpAndSettle();
      expect(find.text('Hiking'), findsNothing);
      await tester.enterText(
        find.descendant(
          of: find.byType(DsSearchBar),
          matching: find.byType(EditableText),
        ),
        'zzz',
      );
      await tester.pumpAndSettle();
      expect(find.text('Nothing found'), findsOneWidget);
    });
  });

  group('MultiSelect', () {
    Widget multi({
      required List<List<String>> changes,
      List<String> values = const [],
      DsFieldAvailability availability = DsFieldAvailability.enabled,
      DsFieldInputMode mode = DsFieldInputMode.picker,
      String? errorText,
    }) => _Host<List<String>>(
      initial: values,
      changes: changes,
      builder: (value, onChanged) => DsMultiSelect<String>(
        label: 'Interests',
        options: _options,
        values: value,
        onChanged: onChanged,
        addLabel: 'Add',
        doneLabel: 'Done',
        placeholder: 'Not selected',
        searchPlaceholder: 'Search',
        emptyText: 'Nothing found',
        helperText: 'Several allowed',
        errorText: errorText,
        inputMode: mode,
        availability: availability,
      ),
    );

    testWidgets('Empty: placeholder and Add; Filled: chips in option order', (
      tester,
    ) async {
      await _pump(tester, multi(changes: []));
      expect(find.text('Not selected'), findsOneWidget);
      expect(find.byType(DsAssistChip), findsOneWidget);
      await _pump(tester, multi(changes: [], values: ['run', 'hike']));
      final chips = tester
          .widgetList<DsInputChip>(find.byType(DsInputChip))
          .map((chip) => chip.label);
      expect(chips, ['Hiking', 'Running']);
      expect(find.text('Not selected'), findsNothing);
    });

    testWidgets('checkboxes in a sheet; Done closes; remove a chip', (
      tester,
    ) async {
      final changes = <List<String>>[];
      await _pump(tester, multi(changes: changes, values: ['hike']));
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.byType(DsCheckbox), findsNWidgets(4));
      await tester.tap(find.text('Running').last);
      await tester.pumpAndSettle();
      expect(changes.last, ['hike', 'run']);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.byType(DsCheckbox), findsNothing);
      expect(find.byType(DsInputChip), findsNWidgets(2));
      await tester.tap(find.bySemanticsLabel('Remove Hiking'));
      await tester.pumpAndSettle();
      expect(changes.last, ['run']);
    });

    testWidgets('from 840: popover; Editable filters with a search bar', (
      tester,
    ) async {
      await _pump(
        tester,
        multi(changes: [], mode: DsFieldInputMode.editable),
        width: 1280,
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.byType(DsPopover), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byType(DsSearchBar),
          matching: find.byType(EditableText),
        ),
        'board',
      );
      await tester.pumpAndSettle();
      expect(find.byType(DsCheckbox), findsOneWidget);
    });

    testWidgets('Read-only: no Add, no remove; error replaces helper', (
      tester,
    ) async {
      await _pump(
        tester,
        multi(
          changes: [],
          values: ['hike'],
          availability: DsFieldAvailability.readOnly,
        ),
      );
      expect(find.byType(DsAssistChip), findsNothing);
      expect(
        tester.widget<DsInputChip>(find.byType(DsInputChip)).onRemoved,
        isNull,
      );
      await _pump(tester, multi(changes: [], errorText: 'Choose one'));
      expect(find.text('Several allowed'), findsNothing);
      expect(find.text('Choose one'), findsOneWidget);
    });
  });
}
