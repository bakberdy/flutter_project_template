import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/search/internal/ds_search_control.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/desktop_harness.dart';
import '../support/fake_illustration.dart';

const _options = [DsSelectOption(value: 1, label: 'Cafe')];

void main() {
  useFakeIllustration();

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    required bool desktop,
    double width = 600,
  }) {
    final sized = SizedBox(width: width, child: child);
    return pumpDesktop(
      tester,
      desktop ? DsDesktopTheme(child: sized) : sized,
    );
  }

  Rect pill(WidgetTester tester) => tester.getRect(
    find
        .ancestor(of: find.text('Cafe'), matching: find.byType(DecoratedBox))
        .first,
  );

  testWidgets('a select is laid out like a text field', (tester) async {
    Widget select({String? error}) => DsSelectField<int>(
      label: 'Subtype',
      helperText: 'Pick one',
      errorText: error,
      options: _options,
      value: 1,
      onChanged: (_) {},
    );
    await pump(tester, select(), desktop: true);
    expect(tester.takeException(), isNull);
    final label = tester.getRect(find.text('Subtype'));
    expect(label.left, 0);
    expect(pill(tester).top, greaterThan(label.bottom));
    expect(pill(tester).size, const Size(600, DsSize.textFieldMedium));
    expect(
      tester.getRect(find.text('Pick one')).top,
      greaterThan(pill(tester).bottom),
    );

    await pump(tester, select(error: 'Required'), desktop: true);
    expect(
      tester.getRect(find.text('Required')).top,
      greaterThan(pill(tester).bottom),
    );
    expect(find.text('Pick one'), findsNothing);

    // The mobile app keeps the picker row.
    await pump(tester, select(), desktop: false);
    expect(pill(tester).right, 600);
    expect(pill(tester).height, DsSize.pickerRowPill);
    expect(pill(tester).left, greaterThan(300));
  });

  testWidgets('label and height match a text field beside it', (tester) async {
    await pump(
      tester,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(child: DsTextField(label: 'Name')),
          Expanded(
            child: DsSelectField<int>(
              label: 'Subtype',
              options: _options,
              value: 1,
              onChanged: (_) {},
            ),
          ),
        ],
      ),
      desktop: true,
    );
    final name = tester.widget<Text>(find.text('Name'));
    final subtype = tester.widget<Text>(find.text('Subtype'));
    expect(subtype.style?.fontSize, name.style?.fontSize);
    expect(subtype.style?.color, name.style?.color);
    expect(
      tester.getRect(find.byType(DsTextField)).bottom,
      pill(tester).bottom,
    );
  });

  testWidgets('a search keeps its height with the clear button', (
    tester,
  ) async {
    Future<double> heightOf(String query, {required bool desktop}) async {
      final controller = TextEditingController(text: query);
      addTearDown(controller.dispose);
      await pump(
        tester,
        DsSearchBar(placeholder: 'Name', controller: controller),
        desktop: desktop,
      );
      return tester.getSize(find.byType(DsSearchControl)).height;
    }

    expect(await heightOf('', desktop: true), DsSize.buttonMedium);
    expect(await heightOf('Dana', desktop: true), DsSize.buttonMedium);
    expect(await heightOf('Dana', desktop: false), 48);
  });

  testWidgets('a state action hugs; a banner takes its tone', (tester) async {
    Widget view() => Column(
      children: [
        DsStateView(
          illustration: fakeIllustration,
          title: 'Title',
          description: 'Description',
          actionLabel: 'Retry',
          onAction: () {},
        ),
        const DsBanner(title: 'Overdue', tone: DsBannerTone.error),
      ],
    );
    Color tint() => tester
        .widget<ColoredBox>(
          find
              .descendant(
                of: find.byType(DsBanner),
                matching: find.byType(ColoredBox),
              )
              .first,
        )
        .color;
    await pump(tester, view(), desktop: true);
    expect(tester.getSize(find.byType(DsButton)).width, lessThan(300));
    final scheme = DsTheme.light().colorScheme;
    expect(tint(), scheme.error.withValues(alpha: DsState.tint));

    await pump(tester, view(), desktop: false);
    expect(tester.getSize(find.byType(DsButton)).width, 600 - 48);
    expect(
      tint(),
      tester
          .element(find.byType(DsBanner))
          .dsBrand
          .brand
          .withValues(alpha: DsState.tint),
    );
  });

  testWidgets('a dialog opened below it has the desktop look', (tester) async {
    late bool inDialog;
    await pump(
      tester,
      Builder(
        builder: (context) => DsButton(
          label: 'open',
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) {
              inDialog = DsDesktopTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      ),
      desktop: true,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(inDialog, isTrue);
  });
}
