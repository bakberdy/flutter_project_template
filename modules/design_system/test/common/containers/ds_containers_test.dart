import 'package:design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

const _title = 'Заголовок';
const _body = 'Краткое описание содержимого. Текст переносится по ширине.';

Widget _stretched(Widget child) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [child],
);

Widget _rtl(Widget child) => Directionality(
  textDirection: TextDirection.rtl,
  child: _stretched(child),
);

final _cardNode = find.descendant(
  of: find.byType(DsCard),
  matching: find.byType(MergeSemantics),
);

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Material).first).dsColors;

/// The outer surface decoration of the only container or card.
ShapeDecoration _surface(WidgetTester tester, Type type) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(type),
        matching: find.byType(DecoratedBox),
      ),
    )
    .map((box) => box.decoration)
    .whereType<ShapeDecoration>()
    .firstWhere((decoration) => decoration.color != null);

/// Whether the surface of [type] draws the focus ring.
bool _hasFocusRing(WidgetTester tester, Type type) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(type),
        matching: find.byType(DecoratedBox),
      ),
    )
    .any(
      (box) =>
          box.position == DecorationPosition.foreground &&
          box.decoration is ShapeDecoration &&
          (box.decoration as ShapeDecoration).color == null,
    );

/// The side of the foreground stroke drawn over the content of [type].
BorderSide? _foregroundSide(WidgetTester tester, Type type) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(type),
        matching: find.byType(DecoratedBox),
      ),
    )
    .where((box) => box.position == DecorationPosition.foreground)
    .map((box) => box.decoration)
    .whereType<ShapeDecoration>()
    .map((decoration) => (decoration.shape as RoundedRectangleBorder).side)
    .where((side) => side != BorderSide.none)
    .firstOrNull;

void main() {
  group('DsContainer', () {
    for (final appearance in DsContainerAppearance.values) {
      testWidgets('${appearance.name}: Corner/Large surface per Figma', (
        tester,
      ) async {
        await pumpAction(
          tester,
          DsContainer(
            appearance: appearance,
            title: _title,
            body: const Text(_body),
          ),
          layout: _stretched,
        );
        final scheme = _scheme(tester);
        final surface = _surface(tester, DsContainer);
        final shape = surface.shape as RoundedRectangleBorder;
        expect(shape.borderRadius, DsShape.radiusLarge);
        switch (appearance) {
          case DsContainerAppearance.filled:
            expect(surface.color, scheme.surfaceContainerHighest);
            expect(shape.side, BorderSide.none);
            expect(surface.shadows, isEmpty);
          case DsContainerAppearance.outlined:
            expect(surface.color, scheme.surface);
            // The stroke is painted above the content, never under it.
            final stroke = _foregroundSide(tester, DsContainer);
            expect(stroke?.color, scheme.outlineVariant);
            expect(stroke?.width, 1);
          case DsContainerAppearance.elevated:
            expect(surface.color, scheme.surfaceContainerLow);
            expect(
              surface.shadows,
              tester.element(find.byType(DsContainer)).dsElevations.level1,
            );
        }
      });
    }

    testWidgets('padding 16, gap 12, fills the width, hugs the height', (
      tester,
    ) async {
      var tapped = 0;
      await pumpAction(
        tester,
        DsContainer(
          title: _title,
          body: const Text(_body),
          actionLabel: 'Подробнее',
          onAction: () => tapped++,
        ),
        layout: _stretched,
      );
      final box = tester.getRect(find.byType(DsContainer));
      final title = tester.getRect(find.text(_title));
      final body = tester.getRect(find.text(_body));
      final action = tester.getRect(find.byType(DsButton));
      expect(box.width, 440);
      expect(title.top - box.top, 16);
      expect(title.left - box.left, 16);
      expect(body.top - title.bottom, 12);
      expect(action.top - body.bottom, 12);
      expect(box.bottom - action.bottom, 16);
      expect(action.left - box.left, 16);
      expect(
        tester.widget<DsButton>(find.byType(DsButton)).type,
        DsButtonType.text,
      );
      final titleStyle = tester.widget<Text>(find.text(_title)).style;
      expect(titleStyle?.fontSize, DsTypeScale.titleMedium.fontSize);
      await tester.tap(find.byType(DsButton));
      expect(tapped, 1);
    });

    testWidgets('title and action are optional', (tester) async {
      await pumpAction(
        tester,
        const DsContainer(body: Text(_body)),
        layout: _stretched,
      );
      expect(find.text(_title), findsNothing);
      expect(find.byType(DsButton), findsNothing);
      final box = tester.getRect(find.byType(DsContainer));
      expect(tester.getRect(find.text(_body)).top - box.top, 16);
    });

    testWidgets('has no hover or focus of its own', (tester) async {
      await pumpAction(
        tester,
        const DsContainer(title: _title, body: Text(_body)),
        layout: _stretched,
      );
      expect(
        find.descendant(
          of: find.byType(DsContainer),
          matching: find.byType(InkWell),
        ),
        findsNothing,
      );
    });
  });

  group('DsCard', () {
    testWidgets('one tap target that fires once', (tester) async {
      var tapped = 0;
      await pumpAction(
        tester,
        DsCard(
          title: _title,
          body: const Text(_body),
          onTap: () => tapped++,
        ),
        layout: _stretched,
      );
      await tester.tap(find.text(_body));
      expect(tapped, 1);
      expect(
        find.descendant(
          of: find.byType(DsCard),
          matching: find.byType(InkWell),
        ),
        findsOneWidget,
      );
    });

    testWidgets('pressed swaps the fill; hover does not', (tester) async {
      await pumpAction(
        tester,
        DsCard(title: _title, body: const Text(_body), onTap: () {}),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      Color layered(double alpha) => Color.alphaBlend(
        scheme.onSurface.withValues(alpha: alpha),
        scheme.surfaceContainerHighest,
      );
      expect(_surface(tester, DsCard).color, scheme.surfaceContainerHighest);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(DsCard)));
      await tester.pump();
      // Hover keeps the resting fill: touch devices have no hover.
      expect(_surface(tester, DsCard).color, scheme.surfaceContainerHighest);

      final press = await tester.startGesture(
        tester.getCenter(find.byType(DsCard)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(_surface(tester, DsCard).color, layered(DsState.pressed));
      await press.up();
      await tester.pump();
    });

    testWidgets('keyboard focus draws the ring', (tester) async {
      await pumpAction(
        tester,
        DsCard(title: _title, onTap: () {}),
        layout: _stretched,
      );
      expect(_hasFocusRing(tester, DsCard), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_hasFocusRing(tester, DsCard), isTrue);
    });

    testWidgets('disabled: 0.38 opacity, no tap, not focusable', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsCard(title: _title, onTap: null),
        layout: _stretched,
      );
      expect(
        tester.widget<Opacity>(find.byType(Opacity)).opacity,
        DsState.disabledContent,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_hasFocusRing(tester, DsCard), isFalse);
      expect(
        tester.getSemantics(_cardNode),
        matchesSemantics(
          label: _title,
          isButton: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('announced as one button with its texts', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsCard(
          title: _title,
          body: const Text(_body),
          semanticLabel: 'Встреча',
          onTap: () {},
        ),
        layout: _stretched,
      );
      final node = tester.getSemantics(_cardNode);
      expect(node.label, contains('Встреча'));
      expect(node.label, contains(_title));
      expect(node.label, contains(_body));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isHeader, isFalse);
      handle.dispose();
    });

    testWidgets('Enter and Space activate the focused card', (tester) async {
      var tapped = 0;
      await pumpAction(
        tester,
        DsCard(title: _title, onTap: () => tapped++),
        layout: _stretched,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(tapped, 2);
    });

    testWidgets('a Compact card in a horizontal list is 240 wide', (
      tester,
    ) async {
      await pumpAction(
        tester,
        SizedBox(
          height: 200,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              DsCard(
                size: DsCardSize.compact,
                title: _title,
                onTap: () {},
              ),
            ],
          ),
        ),
        layout: _stretched,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(DsCard)).width,
        DsSize.containerMinWidth,
      );
    });

    testWidgets('Regular keeps 240 minimum, Compact has none', (tester) async {
      Widget inBox(DsCardSize size) => Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 150,
          child: DsCard(size: size, title: _title, onTap: () {}),
        ),
      );
      await pumpAction(
        tester,
        const SizedBox.shrink(),
        layout: (_) => inBox(DsCardSize.compact),
      );
      final compact = tester.widget<ConstrainedBox>(
        find
            .descendant(
              of: find.byType(DsCard),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      );
      expect(compact.constraints.minWidth, 0);
      await pumpAction(
        tester,
        const SizedBox.shrink(),
        layout: (_) => inBox(DsCardSize.regular),
      );
      final regular = tester.widget<ConstrainedBox>(
        find
            .descendant(
              of: find.byType(DsCard),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      );
      expect(regular.constraints.minWidth, DsSize.containerMinWidth);
    });
  });

  group('DsDivider', () {
    Rect line(WidgetTester tester) => tester.getRect(
      find.descendant(
        of: find.byType(DsDivider),
        matching: find.byType(ColoredBox),
      ),
    );

    for (final (inset, ltr, rtl) in [
      (DsDividerInset.none, (0.0, 440.0), (0.0, 440.0)),
      (DsDividerInset.start, (16.0, 440.0), (0.0, 424.0)),
      (DsDividerInset.both, (16.0, 424.0), (16.0, 424.0)),
    ]) {
      testWidgets('${inset.name}: 1 dp, inset on the leading side', (
        tester,
      ) async {
        await pumpAction(
          tester,
          DsDivider(inset: inset),
          layout: _stretched,
        );
        expect(line(tester).height, 1);
        expect((line(tester).left, line(tester).right), ltr);
        expect(
          tester
              .widget<ColoredBox>(
                find.descendant(
                  of: find.byType(DsDivider),
                  matching: find.byType(ColoredBox),
                ),
              )
              .color,
          _scheme(tester).outlineVariant,
        );

        await pumpAction(tester, DsDivider(inset: inset), layout: _rtl);
        expect((line(tester).left, line(tester).right), rtl);
      });
    }

    testWidgets('hidden from semantics; 64 in an unbounded width', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const Row(mainAxisSize: MainAxisSize.min, children: [DsDivider()]),
      );
      expect(tester.getSize(find.byType(DsDivider)).width, 64);
      expect(
        find.descendant(
          of: find.byType(DsDivider),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  testWidgets('divider and container size inside intrinsic layouts', (
    tester,
  ) async {
    await pumpAction(
      tester,
      const IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: DsDivider()),
            Expanded(child: DsContainer(body: Text(_body))),
          ],
        ),
      ),
      layout: _stretched,
    );
    expect(tester.takeException(), isNull);
    await pumpAction(
      tester,
      const IntrinsicWidth(child: DsDivider(inset: DsDividerInset.both)),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(DsDivider)).height, 1);
  });

  testWidgets('callout and container in a Row take 240', (tester) async {
    await pumpAction(
      tester,
      const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DsCallout(title: _title),
            DsContainer(title: _title),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(DsCallout)).width,
      DsSize.containerMinWidth,
    );
    expect(
      tester.getSize(find.byType(DsContainer)).width,
      DsSize.containerMinWidth,
    );
  });

  group('DsCallout', () {
    const overline = 'АЛМАТЫ · ВСТРЕЧАЕМСЯ ВЖИВУЮ';
    const title = 'Твои люди. Твои планы.';
    const description = 'Походы, настолки и кофе с новыми людьми.';

    DsCallout callout(DsCalloutSize size, DsCalloutAppearance look) =>
        DsCallout(
          size: size,
          appearance: look,
          overline: overline,
          title: title,
          description: description,
          primaryActionLabel: 'Найти запись',
          onPrimaryAction: () {},
          secondaryActionLabel: 'Создать',
          onSecondaryAction: () {},
        );

    for (final size in DsCalloutSize.values) {
      for (final look in DsCalloutAppearance.values) {
        testWidgets('${size.name} ${look.name} per Figma', (tester) async {
          await pumpAction(
            tester,
            callout(size, look),
            width: size == DsCalloutSize.compact ? 440 : 1440,
            layout: _stretched,
          );
          final scheme = _scheme(tester);
          final compact = size == DsCalloutSize.compact;
          final padding = compact ? 20.0 : 40.0;
          final box = tester.getRect(find.byType(DsCallout));
          final decoration =
              tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: find.byType(DsCallout),
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as ShapeDecoration;
          expect(
            decoration.color,
            look == DsCalloutAppearance.filled
                ? scheme.surfaceContainer
                : scheme.surface,
          );
          expect(
            (decoration.shape as RoundedRectangleBorder).borderRadius,
            DsShape.radiusLarge,
          );
          expect(tester.getRect(find.text(overline)).top - box.top, padding);
          expect(tester.getRect(find.text(overline)).left - box.left, padding);
          expect(
            tester.getRect(find.text(title)).top -
                tester.getRect(find.text(overline)).bottom,
            8,
          );
          expect(
            tester.widget<Text>(find.text(title)).style?.fontSize,
            compact
                ? DsTypeScale.headlineSmall.fontSize
                : DsTypeScale.displaySmall.fontSize,
          );
          final buttons = find.byType(DsButton);
          final primary = tester.getRect(buttons.first);
          final secondary = tester.getRect(buttons.last);
          expect(
            primary.top - tester.getRect(find.text(description)).bottom,
            compact ? 20 : 24,
          );
          if (compact) {
            expect(primary.width, box.width - 2 * padding);
            expect(secondary.top - primary.bottom, 12);
          } else {
            expect(primary.width, lessThan(box.width - 2 * padding));
            expect(secondary.left - primary.right, 12);
            expect(secondary.top, primary.top);
          }
          expect(box.bottom - secondary.bottom, padding);
        });
      }
    }

    testWidgets('optional parts are left out', (tester) async {
      await pumpAction(
        tester,
        const DsCallout(title: title),
        layout: _stretched,
      );
      expect(find.text(overline), findsNothing);
      expect(find.byType(DsButton), findsNothing);
      final box = tester.getRect(find.byType(DsCallout));
      expect(box.height, tester.getSize(find.text(title)).height + 40);
    });
  });

  group('layout', () {
    for (final width in [320.0, 1440.0]) {
      testWidgets('no overflow at $width wide with text scale 2', (
        tester,
      ) async {
        await pumpAction(
          tester,
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                DsContainer(
                  title: longLabel,
                  body: const Text(longLabel),
                  actionLabel: longLabel,
                  onAction: () {},
                ),
                DsCard(
                  title: longLabel,
                  body: const Text(longLabel),
                  onTap: () {},
                ),
                const DsDivider(inset: DsDividerInset.both),
                for (final size in DsCalloutSize.values)
                  DsCallout(
                    size: size,
                    overline: longLabel,
                    title: longLabel,
                    description: longLabel,
                    primaryActionLabel: longLabel,
                    onPrimaryAction: () {},
                    secondaryActionLabel: longLabel,
                    onSecondaryAction: () {},
                  ),
              ],
            ),
          ),
          width: width,
          textScale: 2,
          layout: (child) => child,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('DsSectionHeader', () {
    testWidgets('shows title, description and a tappable action', (
      tester,
    ) async {
      var taps = 0;
      await pumpAction(
        tester,
        DsSectionHeader(
          title: 'Сегодня',
          description: 'По вашим интересам: бег',
          actionLabel: 'Все',
          onAction: () => taps++,
        ),
        width: 440,
        layout: _stretched,
      );
      expect(find.text('Сегодня'), findsOneWidget);
      expect(find.text('По вашим интересам: бег'), findsOneWidget);
      await tester.tap(find.text('Все'));
      expect(taps, 1);
      expect(
        tester.getSize(find.byType(DsButton)).height,
        greaterThanOrEqualTo(DsSize.buttonSmall),
      );
    });

    testWidgets('hides the description and the action when absent', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsSectionHeader(title: 'Позже'),
        width: 440,
        layout: _stretched,
      );
      expect(find.byType(DsButton), findsNothing);
      expect(find.byType(Text), findsOneWidget);
    });
  });
}
