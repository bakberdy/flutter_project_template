import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_control.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/accessibility_guidelines.dart';
import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

const _options = [
  DsSelectOption(value: 0, label: 'All'),
  DsSelectOption(value: 1, label: 'A much longer option than the field'),
];

Widget _select(String label, {int value = 0, ValueChanged<int?>? onChanged}) =>
    DsSelectField<int>(
      label: label,
      options: _options,
      value: value,
      onChanged: onChanged ?? (_) {},
    );

Widget _period() => DsDateRangeField(
  label: 'Period',
  applyLabel: 'Apply',
  cancelLabel: 'Cancel',
  firstDate: DateTime(2026),
  lastDate: DateTime(2026, 12, 31),
  value: DateTimeRange(
    start: DateTime(2026, 11, 14),
    end: DateTime(2026, 12, 11),
  ),
  onChanged: (_) {},
);

Widget _languages() => DsFilterField(
  label: 'Language',
  child: DsSegmentedControl(
    semanticLabel: 'Language',
    segments: const [
      DsSegment(label: 'All'),
      DsSegment(label: 'RU'),
    ],
    selectedIndex: 0,
    onChanged: (_) {},
  ),
);

void main() {
  usePackageAssets();

  /// The pill of a picker field: the rounded box around its value.
  Rect pill(WidgetTester tester, String value) => tester.getRect(
    find
        .ancestor(
          of: find.text(value).first,
          matching: find.byType(DecoratedBox),
        )
        .first,
  );

  Future<void> pumpRow(
    WidgetTester tester,
    Widget row, {
    double width = 1112,
  }) => pumpDesktop(tester, SizedBox(width: width, child: row));

  testWidgets('labels above, one height and one baseline, from the left', (
    tester,
  ) async {
    await pumpRow(
      tester,
      DsFilterRow(
        filters: [
          _period(),
          _select('Event type'),
          _select('Category', value: 1),
          _languages(),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    final labels = [
      for (final label in ['Period', 'Event type', 'Category', 'Language'])
        tester.getRect(find.text(label)),
    ];
    expect({for (final rect in labels) rect.top}, hasLength(1));
    expect(labels.first.left, 0);
    final controls = [
      tester.getRect(find.byType(DsFieldControl)),
      pill(tester, 'All'),
      pill(tester, 'A much longer option than the field'),
      tester.getRect(find.byType(DsSegmentedControl)),
    ];
    expect({for (final rect in controls) rect.top}, hasLength(1));
    expect({for (final rect in controls) rect.height}, {48.0});
    for (final rect in controls) {
      expect(rect.top, greaterThan(labels.first.bottom));
      expect(rect.width, inInclusiveRange(256, 288));
    }
  });

  testWidgets('narrow: the filters wrap without overflow', (tester) async {
    await pumpRow(
      tester,
      DsFilterRow(
        filters: [_period(), _select('Event type'), _select('Category')],
      ),
      width: 600,
    );
    expect(tester.takeException(), isNull);
    final first = tester.getRect(find.text('Period'));
    final third = tester.getRect(find.text('Category'));
    expect(third.top, greaterThan(first.top));
    expect(third.left, first.left);
  });

  testWidgets('a search fills the row before the other controls', (
    tester,
  ) async {
    await pumpRow(
      tester,
      DsFilterRow(
        search: const DsSearchBar(placeholder: 'Name'),
        filters: [_select('Event type')],
        action: DsButton(
          label: 'Filters',
          type: DsButtonType.outlined,
          expand: false,
          onPressed: () {},
        ),
      ),
    );
    final search = tester.getRect(find.byType(DsSearchBar));
    final action = tester.getRect(find.byType(DsButton));
    expect(search.left, 0);
    expect(action.right, 1112);
    expect(search.bottom, pill(tester, 'All').bottom);
    expect(action.bottom, search.bottom);
  });

  testWidgets('a select opens its list and reports the choice', (tester) async {
    int? chosen;
    await pumpRow(
      tester,
      DsFilterRow(
        filters: [_select('Event type', onChanged: (value) => chosen = value)],
      ),
    );
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A much longer option than the field'));
    await tester.pumpAndSettle();
    expect(chosen, 1);
  });

  testWidgets('outside a filter row a select keeps the picker row', (
    tester,
  ) async {
    await pumpRow(tester, _select('Event type'), width: 400);
    final label = tester.getRect(find.text('Event type'));
    final value = pill(tester, 'All');
    expect(value.height, DsSize.pickerRowPill);
    expect(value.center.dy, closeTo(label.center.dy, 0.5));
    expect(value.right, 400);
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    await pumpRow(
      tester,
      DsFilterRow(filters: [_period(), _select('Event type'), _languages()]),
    );
    await expectAccessibilityGuidelines(tester);
  });
}
