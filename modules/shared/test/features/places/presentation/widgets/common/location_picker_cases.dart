import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../support/product_harness.dart';

const _title = 'Выбрать место';
const _visit = 'Место активности';
const _meet = 'Точка сбора';
const _cancel = 'Отмена';

/// BRQ-04 S7 step 4 «Choose this place».
const _choose = 'Выбрать это место';
const _place = 'Көк-Жайлау';
const _address = 'Алматы, Казахстан';
const _errorTitle = 'Не удалось загрузить места';
const _errorMessage =
    'Нет соединения с интернетом. Введите адрес в поле поиска.';

/// A runtime value, so the const constructor checks run at test time.
String _runtime(String value) => value;

/// The screen's place search.
Widget _search({String? value}) => DsCombobox<String>(
  label: 'Название или адрес',
  options: [if (value != null) DsSelectOption(value: value, label: value)],
  value: value,
  placeholder: 'Найти место',
);

/// The catalog results under the field.
Widget _results(List<String> log) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    for (final place in ['Медеу', 'Иле-Алатауский парк'])
      DsSettingsRow(title: place, onTap: () => log.add('result $place')),
  ],
);

Widget _picker({
  required bool desktop,
  LocationPickerStatus status = LocationPickerStatus.search,
  LocationPickerTarget target = LocationPickerTarget.visit,
  List<String>? log,
  bool chips = true,
  bool retry = true,
  String? selectedLabel = 'Выбранное место',
  String? selectedAddress = _address,
}) {
  final events = log ?? <String>[];
  final selected = status == LocationPickerStatus.selected;
  final error = status == LocationPickerStatus.error;
  return desktop
      ? DesktopLocationPicker(
          title: _title,
          target: target,
          status: status,
          search: _search(value: selected ? _place : null),
          cancelLabel: _cancel,
          onCancel: () => events.add('cancel'),
          confirmLabel: _choose,
          onConfirm: () => events.add('confirm'),
          visitLabel: _visit,
          meetLabel: _meet,
          onTargetChanged: chips
              ? (value) => events.add('target $value')
              : null,
          results: _results(events),
          selectedLabel: selectedLabel,
          selectedName: selected ? _place : null,
          selectedAddress: selectedAddress,
          errorTitle: error ? _errorTitle : null,
          errorMessage: error ? _errorMessage : null,
          retryLabel: 'Повторить',
          onRetry: retry ? () => events.add('retry') : null,
        )
      : MobileLocationPicker(
          title: _title,
          target: target,
          status: status,
          search: _search(value: selected ? _place : null),
          cancelLabel: _cancel,
          onCancel: () => events.add('cancel'),
          confirmLabel: _choose,
          onConfirm: () => events.add('confirm'),
          visitLabel: _visit,
          meetLabel: _meet,
          onTargetChanged: chips
              ? (value) => events.add('target $value')
              : null,
          results: _results(events),
          selectedLabel: selectedLabel,
          selectedName: selected ? _place : null,
          selectedAddress: selectedAddress,
          errorTitle: error ? _errorTitle : null,
          errorMessage: error ? _errorMessage : null,
          retryLabel: 'Повторить',
          onRetry: retry ? () => events.add('retry') : null,
        );
}

final Finder _close = find.byWidgetPredicate(
  (widget) => widget is DsIconButton && widget.icon == DsIcons.close,
);

DsButton _button(WidgetTester tester, String label) =>
    tester.widget<DsButton>(find.widgetWithText(DsButton, label));

/// [_picker] for the platform picker tests.
Widget samplePicker({
  required bool desktop,
  LocationPickerStatus status = LocationPickerStatus.search,
}) => _picker(desktop: desktop, status: status);

/// The title of [samplePicker].
const String sampleTitle = _title;

/// The cases both location pickers share: mobile, or [desktop].
void locationPickerCases({required bool desktop}) {
  final kind = desktop ? 'desktop' : 'mobile';
  final width = desktop ? 960.0 : 408.0;

  group('$kind LocationPicker', () {
    testWidgets('search: field, results; Choose disabled', (tester) async {
      final log = <String>[];
      await pumpProduct(
        tester,
        _picker(desktop: desktop, log: log),
        width: width,
      );
      expect(find.text(_title), findsOneWidget);
      expect(find.byType(DsCombobox<String>), findsOneWidget);
      expect(find.text('Медеу'), findsOneWidget);
      expect(find.text(_place), findsNothing);
      expect(_button(tester, _choose).onPressed, isNull);
      await tester.tap(find.text('Медеу'));
      await tester.tap(find.text(_cancel));
      await tester.tap(find.bySemanticsLabel('Закрыть'));
      expect(log, ['result Медеу', 'cancel', 'cancel']);
    });

    testWidgets('selected: place block (live), Choose enabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await pumpProduct(
        tester,
        _picker(
          desktop: desktop,
          status: LocationPickerStatus.selected,
          log: log,
        ),
        width: width,
      );
      expect(find.text('Медеу'), findsNothing);
      expect(find.text('Выбранное место'), findsOneWidget);
      expect(find.text(_address), findsOneWidget);
      final block = find.ancestor(
        of: find.text(_address),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && (widget.properties.liveRegion ?? false),
        ),
      );
      expect(block, findsOneWidget);
      expect(
        find.descendant(of: block, matching: find.text(_place)),
        findsOneWidget,
        reason: 'the place name is announced with the block',
      );
      await tester.tap(find.text(_choose));
      expect(log, ['confirm']);
      handle.dispose();
    });

    testWidgets('selected: empty label and address hide like null', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        _picker(
          desktop: desktop,
          status: LocationPickerStatus.selected,
          selectedLabel: '',
          selectedAddress: '',
        ),
        width: width,
      );
      expect(find.text('Выбранное место'), findsNothing);
      expect(find.text(_address), findsNothing);
      expect(
        find.descendant(
          of: find.byType(
            desktop ? DesktopLocationPicker : MobileLocationPicker,
          ),
          matching: find.text(_place),
        ),
        findsWidgets,
      );
    });

    testWidgets('error: state view with Retry instead of results', (
      tester,
    ) async {
      final log = <String>[];
      await pumpProduct(
        tester,
        _picker(
          desktop: desktop,
          status: LocationPickerStatus.error,
          log: log,
        ),
        width: width,
      );
      expect(find.byType(DsStateView), findsOneWidget);
      expect(find.text(_errorTitle), findsOneWidget);
      expect(find.text('Медеу'), findsNothing);
      expect(find.byType(DsCombobox<String>), findsOneWidget);
      expect(_button(tester, _choose).onPressed, isNull);
      await tester.tap(find.text('Повторить'));
      expect(log, ['retry']);
      expect(
        find.ancestor(
          of: find.byType(DsStateView),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && (widget.properties.liveRegion ?? false),
          ),
        ),
        findsOneWidget,
      );
      await pumpProduct(
        tester,
        _picker(
          desktop: desktop,
          status: LocationPickerStatus.error,
          retry: false,
        ),
        width: width,
      );
      expect(find.text('Повторить'), findsNothing);
    });

    testWidgets('target chips: selected announced, the other switches', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await pumpProduct(
        tester,
        _picker(
          desktop: desktop,
          target: LocationPickerTarget.meet,
          log: log,
        ),
        width: width,
      );
      expect(
        tester.getSemantics(find.text(_meet)),
        isSemantics(
          isSelected: true,
          hasSelectedState: true,
          isInMutuallyExclusiveGroup: true,
        ),
      );
      expect(find.byType(DsChoiceChip), findsNWidgets(2));
      // A repeated tap on the selected target does nothing.
      await tester.tap(find.text(_meet));
      await tester.tap(find.text(_visit));
      expect(log, ['target LocationPickerTarget.visit']);
      await pumpProduct(
        tester,
        _picker(desktop: desktop, chips: false),
        width: width,
      );
      expect(find.byType(DsChoiceChip), findsNothing);
      handle.dispose();
    });

    testWidgets('asserts: way out, selected name, error texts', (tester) async {
      expect(
        () => MobileLocationPicker(
          title: _title,
          target: LocationPickerTarget.visit,
          status: LocationPickerStatus.search,
          search: const SizedBox(),
          cancelLabel: _runtime(''),
          onCancel: () {},
          confirmLabel: _choose,
          onConfirm: null,
        ),
        throwsAssertionError,
      );
      expect(
        () => DesktopLocationPicker(
          title: _title,
          target: LocationPickerTarget.visit,
          status: LocationPickerStatus.selected,
          search: const SizedBox(),
          cancelLabel: _cancel,
          onCancel: () {},
          confirmLabel: _choose,
          onConfirm: null,
          selectedName: _runtime(''),
        ),
        throwsAssertionError,
      );
      expect(
        () => MobileLocationPicker(
          title: _title,
          target: LocationPickerTarget.visit,
          status: LocationPickerStatus.error,
          search: const SizedBox(),
          cancelLabel: _cancel,
          onCancel: () {},
          confirmLabel: _choose,
          onConfirm: null,
          errorTitle: _errorTitle,
        ),
        throwsAssertionError,
      );
      expect(
        () => MobileLocationPicker(
          title: _title,
          target: LocationPickerTarget.visit,
          status: LocationPickerStatus.search,
          search: const SizedBox(),
          cancelLabel: _cancel,
          onCancel: () {},
          confirmLabel: _choose,
          onConfirm: null,
          onTargetChanged: (_) {},
          visitLabel: _visit,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('bounded height: actions fixed at the bottom', (tester) async {
      await pumpProduct(
        tester,
        SizedBox(height: 400, child: _picker(desktop: desktop)),
        width: width,
      );
      expect(tester.takeException(), isNull);
      final box = tester.getRect(
        find.byType(
          desktop ? DesktopLocationPicker : MobileLocationPicker,
        ),
      );
      final cancel = tester.getRect(find.widgetWithText(DsButton, _cancel));
      final choose = tester.getRect(find.widgetWithText(DsButton, _choose));
      final padding = desktop ? 24.0 : 16.0;
      final lowest = desktop ? choose : cancel;
      expect(lowest.bottom, closeTo(box.bottom - padding, 1));
      if (desktop) {
        expect(choose.left, closeTo(cancel.right + 12, 1));
      } else {
        expect(cancel.top, closeTo(choose.bottom + 12, 1));
      }
    });

    testWidgets('RTL mirrors; 320 × 2 does not overflow', (tester) async {
      await pumpProduct(
        tester,
        _picker(desktop: desktop),
        width: width,
        direction: TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
      final box = tester.getRect(
        find.byType(
          desktop ? DesktopLocationPicker : MobileLocationPicker,
        ),
      );
      final padding = desktop ? 24.0 : 16.0;
      expect(tester.getRect(_close).left, closeTo(box.left + padding, 1));
      await pumpProduct(
        tester,
        _picker(desktop: desktop, status: LocationPickerStatus.selected),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
