import 'dart:ui' show SemanticsRole, Tristate;

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/search/internal/ds_search_result_row.dart';
import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import '../inputs/support/input_harness.dart';

const _suggestions = [
  DsSearchResult(text: 'Hike to Kok-Zhailau', meta: 'Meetups'),
  DsSearchResult(
    text: 'Medeu trail',
    icon: DsIcons.mapPin,
    meta: 'Places',
  ),
  DsSearchResult(text: 'Hikes', icon: DsIcons.plansOutline),
];

final Finder _rows = find.byType(DsSearchResultRow);

void main() {
  usePackageAssets();

  group('DsSearchQuickResults layout', () {
    testWidgets('padding 8, header padding 8, rows 48 with padding 12 · 16', (
      tester,
    ) async {
      await pumpField(
        tester,
        DsSearchQuickResults(
          content: DsSearchResultsContent.suggestions,
          header: 'Suggestions',
          results: _suggestions,
          actionLabel: 'Show all results',
          onAction: () {},
          onSelected: (_) {},
        ),
      );
      final root = tester.getRect(find.byType(DsSearchQuickResults));
      expect(root.width, 440);
      final header = tester.getRect(find.text('Suggestions'));
      expect(header.left - root.left, 16);
      expect(header.top - root.top, 16);

      final first = tester.getRect(_rows.first);
      expect(first.left - root.left, 8);
      expect(root.right - first.right, 8);
      expect(first.top - header.bottom, 8 + 4);
      expect(first.height, 48);
      expect(tester.getRect(_rows.at(1)).top - first.bottom, 4);

      final icon = tester.getRect(
        find.descendant(of: _rows.first, matching: find.byType(DsIcon)),
      );
      expect(icon.size, const Size.square(20));
      expect(icon.left - first.left, 16);
      final text = tester.getRect(find.text('Hike to Kok-Zhailau'));
      expect(text.left - icon.right, 12);
      expect(first.right - tester.getRect(find.text('Meetups')).right, 16);

      final button = tester.getRect(find.byType(DsButton));
      expect(button.width, first.width);
      expect(button.top - tester.getRect(_rows.last).bottom, 4);
      expect(root.bottom - button.bottom, 8);

      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(DsSearchQuickResults),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as ShapeDecoration;
      final scheme = schemeIn(tester);
      expect(decoration.color, scheme.surfaceContainerLow);
      final shape = decoration.shape as RoundedRectangleBorder;
      expect(shape.borderRadius, DsShape.radiusLarge);
      expect(shape.side.color, scheme.outlineVariant);
      expect(shape.side.width, 1);
    });

    for (final width in [320.0, 1440.0]) {
      testWidgets('long rows ellipsize at $width wide and text scale 2', (
        tester,
      ) async {
        await pumpField(
          tester,
          const DsSearchQuickResults(
            content: DsSearchResultsContent.suggestions,
            header: longLabel,
            results: [
              DsSearchResult(text: longLabel, meta: longLabel),
              DsSearchResult(text: longLabel, meta: 'Places'),
            ],
            actionLabel: longLabel,
          ),
          width: width,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        final text = tester.widget<Text>(find.text(longLabel).at(1));
        expect(text.maxLines, 1);
        expect(text.overflow, TextOverflow.ellipsis);
        expect(tester.getSize(_rows.first).height, greaterThan(48));
      });

      testWidgets('recent rows with remove fit at $width and scale 2', (
        tester,
      ) async {
        await pumpField(
          tester,
          DsSearchQuickResults(
            content: DsSearchResultsContent.recent,
            header: 'Recent',
            results: const [DsSearchResult(text: longLabel)],
            onRemove: (_) {},
          ),
          width: width,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('DsSearchQuickResults content', () {
    testWidgets('recent: clock icons, remove fires onRemove only', (
      tester,
    ) async {
      final removed = <DsSearchResult>[];
      final selected = <DsSearchResult>[];
      var cleared = 0;
      await pumpField(
        tester,
        DsSearchQuickResults(
          content: DsSearchResultsContent.recent,
          header: 'Recent',
          results: _suggestions,
          onRemove: removed.add,
          onSelected: selected.add,
          actionLabel: 'Clear history',
          onAction: () => cleared++,
        ),
      );
      final icons = tester.widgetList<DsIcon>(
        find.descendant(of: _rows, matching: find.byType(DsIcon)),
      );
      expect(
        icons.map((icon) => icon.icon).toSet(),
        {DsIcons.clock, DsIcons.close},
      );
      // Meta labels belong to suggestions only.
      expect(find.text('Meetups'), findsNothing);
      // The remove button keeps the row at 48.
      expect(tester.getSize(_rows.first).height, 48);

      await tester.tap(
        find.descendant(
          of: _rows.at(1),
          matching: find.byType(DsIconButton),
        ),
      );
      expect(removed, [_suggestions[1]]);
      expect(selected, isEmpty);

      await tester.tap(find.text('Hikes'));
      expect(selected, [_suggestions[2]]);

      await tester.tap(find.text('Clear history'));
      expect(cleared, 1);
    });

    testWidgets('suggestions: caller icons and meta labels', (tester) async {
      await pumpField(
        tester,
        const DsSearchQuickResults(
          content: DsSearchResultsContent.suggestions,
          results: _suggestions,
        ),
      );
      final icons = tester
          .widgetList<DsIcon>(
            find.descendant(of: _rows, matching: find.byType(DsIcon)),
          )
          .map((icon) => icon.icon);
      expect(icons, [
        DsIcons.search,
        DsIcons.mapPin,
        DsIcons.plansOutline,
      ]);
      expect(find.text('Places'), findsOneWidget);
      expect(find.byType(DsIconButton), findsNothing);
    });

    testWidgets('loading: header and live loading text', (tester) async {
      await pumpField(
        tester,
        const DsSearchQuickResults(
          content: DsSearchResultsContent.loading,
          header: 'Suggestions',
          loadingText: 'Searching…',
          results: _suggestions,
        ),
      );
      expect(find.text('Suggestions'), findsOneWidget);
      expect(_rows, findsNothing);
      final data = tester
          .getSemantics(find.text('Searching…'))
          .getSemanticsData();
      expect(data.flagsCollection.isLiveRegion, isTrue);
    });

    testWidgets('empty: icon, title, description, live, no header', (
      tester,
    ) async {
      await pumpField(
        tester,
        const DsSearchQuickResults(
          content: DsSearchResultsContent.empty,
          header: 'Suggestions',
          emptyTitle: 'Nothing found',
          emptyDescription: 'Try another word.',
        ),
      );
      expect(find.text('Suggestions'), findsNothing);
      expect(
        tester.widget<DsIcon>(find.byType(DsIcon)).icon,
        DsIcons.search,
      );
      final data = tester
          .getSemantics(find.text('Nothing found'))
          .getSemanticsData();
      expect(data.flagsCollection.isLiveRegion, isTrue);
      expect(data.label, contains('Try another word.'));
      expect(find.byType(DsButton), findsNothing);
    });

    testWidgets('error: retry action fires onAction', (tester) async {
      var retried = 0;
      await pumpField(
        tester,
        DsSearchQuickResults(
          content: DsSearchResultsContent.error,
          errorTitle: 'Could not load results',
          errorDescription: 'Check the connection.',
          actionLabel: 'Retry',
          onAction: () => retried++,
        ),
      );
      expect(
        tester.widget<DsIcon>(find.byType(DsIcon).first).icon,
        DsIcons.error,
      );
      final title = tester.getRect(find.text('Could not load results'));
      final root = tester.getRect(find.byType(DsSearchQuickResults));
      // Results padding 8 + feedback padding 16.
      expect(title.left - root.left, 24);
      await tester.tap(find.text('Retry'));
      expect(retried, 1);
      expect(
        tester
            .getSemantics(find.text('Could not load results'))
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
    });

    testWidgets('semantics: a list of selectable items', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpField(
        tester,
        DsSearchQuickResults(
          content: DsSearchResultsContent.suggestions,
          results: _suggestions,
          highlightedIndex: 1,
          onSelected: (_) {},
        ),
      );
      final item = tester.getSemantics(_rows.at(1)).getSemanticsData();
      expect(item.role, SemanticsRole.listItem);
      expect(item.label, 'Medeu trail');
      expect(item.value, 'Places');
      expect(item.flagsCollection.isSelected, Tristate.isTrue);
      expect(
        tester
            .getSemantics(_rows.first)
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        Tristate.isFalse,
      );
      expect(
        tester.getSemantics(_rows.first).parent?.getSemanticsData().role,
        SemanticsRole.list,
      );
      handle.dispose();
    });

    testWidgets('highlighted row: focus layer and Primary ring', (
      tester,
    ) async {
      await pumpField(
        tester,
        const DsSearchQuickResults(
          content: DsSearchResultsContent.suggestions,
          results: _suggestions,
          highlightedIndex: 0,
        ),
      );
      final boxes = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: _rows.first,
              matching: find.byType(DecoratedBox),
            ),
          )
          .toList();
      final scheme = schemeIn(tester);
      expect(
        (boxes.first.decoration as ShapeDecoration).color,
        scheme.onSurface.withValues(alpha: DsState.focus),
      );
      final ring = boxes.firstWhere(
        (box) => box.position == DecorationPosition.foreground,
      );
      final side =
          ((ring.decoration as ShapeDecoration).shape as RoundedRectangleBorder)
              .side;
      expect(side.color, scheme.primary);
      expect(side.width, 2);
    });
  });

  group('DsSearchQuickResults review fixes', () {
    testWidgets('pressing remove paints no pressed layer on the row', (
      tester,
    ) async {
      await pumpField(
        tester,
        DsSearchQuickResults(
          content: DsSearchResultsContent.recent,
          results: _suggestions,
          onSelected: (_) {},
          onRemove: (_) {},
        ),
      );
      Color? rowLayer() =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: _rows.first,
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as ShapeDecoration)
              .color;

      final gesture = await tester.startGesture(
        tester.getCenter(
          find.descendant(
            of: _rows.first,
            matching: find.byType(DsIconButton),
          ),
        ),
      );
      await tester.pump(kPressTimeout + const Duration(milliseconds: 50));
      expect(rowLayer(), isNull);
      await gesture.up();
      await tester.pump();

      // A press on the row itself still paints it.
      final rowPress = await tester.startGesture(
        tester.getCenter(find.text('Hike to Kok-Zhailau')),
      );
      await tester.pump(kPressTimeout + const Duration(milliseconds: 50));
      expect(
        rowLayer(),
        schemeIn(tester).onSurface.withValues(alpha: DsState.pressed),
      );
      await rowPress.up();
    });

    test('value tells apart rows with the same text', () {
      const a = DsSearchResult(text: 'Hikes', value: 1);
      const b = DsSearchResult(text: 'Hikes', value: 2);
      expect(a == b, isFalse);
      expect(a, const DsSearchResult(text: 'Hikes', value: 1));
      expect(
        a.hashCode,
        const DsSearchResult(text: 'Hikes', value: 1).hashCode,
      );
    });

    test('each content needs its text', () {
      expect(
        () => DsSearchQuickResults(
          content: DsSearchResultsContent.loading,
          loadingText: '',
        ),
        throwsAssertionError,
      );
      expect(
        () => DsSearchQuickResults(
          content: DsSearchResultsContent.empty,
        ),
        throwsAssertionError,
      );
      expect(
        () => DsSearchQuickResults(
          content: DsSearchResultsContent.error,
        ),
        throwsAssertionError,
      );
    });

    for (final content in [
      DsSearchResultsContent.recent,
      DsSearchResultsContent.suggestions,
    ]) {
      testWidgets('${content.name} needs at least one result', (
        tester,
      ) async {
        await pumpField(tester, DsSearchQuickResults(content: content));
        expect(tester.takeException(), isAssertionError);
      });
    }
  });
}
