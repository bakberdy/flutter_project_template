import 'package:design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

// Short enough for one line in the test font.
const _title = 'Вопрос';
const _answer = 'Ответ на вопрос';

/// An accordion that keeps its own expansion, the way an app uses it.
class _Host extends StatefulWidget {
  const _Host({
    this.title = _title,
    this.enabled = true,
    this.content = const Text(_answer),
    super.key,
  });

  final String title;
  final bool enabled;
  final Widget content;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  bool expanded = false;

  void setExpanded(bool value) => setState(() => expanded = value);

  @override
  Widget build(BuildContext context) => DsAccordion(
    title: widget.title,
    content: widget.content,
    expanded: expanded,
    onExpansionChanged: widget.enabled
        ? (value) => setState(() => expanded = value)
        : null,
  );
}

Widget Function(Widget) _at(double width, {bool reduceMotion = false}) =>
    (child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: reduceMotion),
        child: SingleChildScrollView(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    );

double _arrowTurns(WidgetTester tester) => tester
    .widget<RotationTransition>(
      find.ancestor(
        of: find.byType(DsIcon),
        matching: find.byType(RotationTransition),
      ),
    )
    .turns
    .value;

Color? _background(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(DsAccordion),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is ShapeDecoration &&
                (widget.decoration as ShapeDecoration).color != null,
          ),
        )
        .first,
  );
  return (box.decoration as ShapeDecoration).color;
}

void main() {
  group('DsAccordion', () {
    testWidgets('collapsed: 56 high, padding 16, 20 dp arrow pointing down', (
      tester,
    ) async {
      await pumpAction(tester, const _Host(), layout: _at(358));
      expect(tester.getSize(find.byType(DsAccordion)), const Size(358, 56));
      final title = tester.getRect(find.text(_title));
      expect(title.left, 16);
      expect(title.top, 16);
      final arrow = tester.getRect(find.byType(DsIcon));
      expect(arrow.size, const Size.square(DsSize.accordionArrow));
      expect(arrow.right, 358 - 16);
      expect(arrow.left - title.right, 12);
      expect(_arrowTurns(tester), 0.25);
      expect(find.text(_answer), findsNothing);
      expect(
        tester.getSize(find.byType(InkWell)).height,
        greaterThanOrEqualTo(DsSize.touchTargetMobile),
      );
      final scheme = tester.element(find.byType(DsAccordion)).dsColors;
      expect(_background(tester), scheme.surface);
    });

    testWidgets('tap expands with gap 8 and bottom padding 16, arrow up', (
      tester,
    ) async {
      await pumpAction(tester, const _Host(), layout: _at(358));
      await tester.tap(find.text(_title));
      await tester.pump();
      await tester.pump(DsMotion.durationMedium ~/ 2);
      // Mid-animation the content is partly open.
      final mid = tester.getSize(find.byType(DsAccordion)).height;
      await tester.pumpAndSettle();
      final full = tester.getSize(find.byType(DsAccordion)).height;
      expect(mid, greaterThan(56));
      expect(mid, lessThan(full));

      final title = tester.getRect(find.text(_title));
      final answer = tester.getRect(find.text(_answer));
      expect(answer.top - title.bottom, 8);
      expect(answer.left, 16);
      expect(full - answer.bottom, 16);
      expect(_arrowTurns(tester), -0.25);

      await tester.tap(find.text(_title));
      await tester.pumpAndSettle();
      expect(find.text(_answer), findsNothing);
      expect(tester.getSize(find.byType(DsAccordion)).height, 56);
    });

    testWidgets('Enter and Space toggle from the keyboard', (tester) async {
      await pumpAction(tester, const _Host(), layout: _at(358));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text(_answer), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(find.text(_answer), findsNothing);
    });

    testWidgets('focus shows Surface Container Low and the Primary ring', (
      tester,
    ) async {
      await pumpAction(tester, const _Host(), layout: _at(358));
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final scheme = tester.element(find.byType(DsAccordion)).dsColors;
      expect(_background(tester), scheme.surfaceContainerLow);
      final ring = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(DsAccordion),
              matching: find.byType(DecoratedBox),
            ),
          )
          .firstWhere(
            (box) =>
                box.position == DecorationPosition.foreground &&
                box.decoration is ShapeDecoration,
          );
      final shape = (ring.decoration as ShapeDecoration).shape;
      expect((shape as RoundedRectangleBorder).side.color, scheme.primary);
      expect(shape.borderRadius, DsShape.radiusMedium);
    });

    testWidgets('hover keeps Surface: touch devices have no hover', (
      tester,
    ) async {
      await pumpAction(tester, const _Host(), layout: _at(358));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text(_title)));
      await tester.pump();
      final scheme = tester.element(find.byType(DsAccordion)).dsColors;
      expect(_background(tester), scheme.surface);
    });

    testWidgets('announced as a button with its expanded state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(tester, const _Host(), layout: _at(358));
      expect(
        tester.getSemantics(find.text(_title)),
        matchesSemantics(
          label: _title,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasExpandedState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.tap(find.text(_title));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text(_title)),
        matchesSemantics(
          label: _title,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasExpandedState: true,
          isExpanded: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('disabled is drawn at 0.38 and ignores input', (tester) async {
      await pumpAction(tester, const _Host(enabled: false), layout: _at(358));
      expect(
        tester.widget<Opacity>(find.byType(Opacity)).opacity,
        DsState.disabledContent,
      );
      await tester.tap(find.text(_title));
      await tester.pumpAndSettle();
      expect(find.text(_answer), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text(_answer), findsNothing);
    });

    testWidgets('reduced motion shows and hides content without animation', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const _Host(),
        layout: _at(358, reduceMotion: true),
      );
      await tester.tap(find.text(_title));
      await tester.pump();
      expect(find.text(_answer), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      final answer = tester.getRect(find.text(_answer));
      expect(
        tester.getSize(find.byType(DsAccordion)).height - answer.bottom,
        16,
      );
      await tester.tap(find.text(_title));
      await tester.pump();
      expect(find.text(_answer), findsNothing);
      expect(tester.getSize(find.byType(DsAccordion)).height, 56);
    });

    testWidgets('collapsed content keeps its state', (tester) async {
      final host = GlobalKey<_HostState>();
      await pumpAction(
        tester,
        _Host(key: host, content: const TextField()),
        layout: _at(358),
      );
      host.currentState?.setExpanded(true);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'черновик');
      host.currentState?.setExpanded(false);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(TextField, skipOffstage: false), findsOneWidget);
      host.currentState?.setExpanded(true);
      await tester.pumpAndSettle();
      expect(find.text('черновик'), findsOneWidget);
    });

    testWidgets('collapsing with focus inside moves focus to the header', (
      tester,
    ) async {
      final host = GlobalKey<_HostState>();
      await pumpAction(
        tester,
        _Host(key: host, content: const TextField()),
        layout: _at(358),
      );
      host.currentState?.setExpanded(true);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.pump();
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.focusNode.hasFocus, isTrue);
      host.currentState?.setExpanded(false);
      await tester.pumpAndSettle();
      expect(field.focusNode.hasFocus, isFalse);
      final header = Focus.of(tester.element(find.text(_title)));
      expect(header.hasPrimaryFocus, isTrue);
    });

    testWidgets('long titles wrap without overflow at 320 and 1440, x2', (
      tester,
    ) async {
      for (final width in [320.0, 1440.0]) {
        await pumpAction(
          tester,
          const _Host(title: longLabel),
          width: width,
          textScale: 2,
          layout: _at(width),
        );
        await tester.tap(find.text(longLabel));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (width == 320) {
          expect(
            tester.getSize(find.text(longLabel)).height,
            greaterThan(DsSize.touchTargetMobile),
          );
        }
      }
    });
  });

  group('DsAccordionList', () {
    const items = [
      DsAccordionItem(title: 'Вопрос 1', content: Text('Ответ 1')),
      DsAccordionItem(title: 'Вопрос 2', content: Text('Ответ 2')),
      DsAccordionItem(title: 'Вопрос 3', content: Text('Ответ 3')),
    ];

    testWidgets('a column with gap 8 that fills the width', (tester) async {
      await pumpAction(
        tester,
        const DsAccordionList(items: items),
        width: 600,
        layout: _at(560),
      );
      final accordions = find.byType(DsAccordion);
      expect(accordions, findsNWidgets(3));
      for (var i = 0; i < 3; i++) {
        final rect = tester.getRect(accordions.at(i));
        expect(rect.width, 560);
        expect(rect.top, i * (56 + 8));
      }
    });

    testWidgets('single-open: opening one closes the other', (tester) async {
      final reports = <Set<int>>[];
      await pumpAction(
        tester,
        DsAccordionList(
          items: items,
          initiallyExpanded: const {0},
          onExpansionChanged: reports.add,
        ),
        width: 600,
        layout: _at(560),
      );
      expect(find.text('Ответ 1'), findsOneWidget);
      await tester.tap(find.text('Вопрос 2'));
      await tester.pumpAndSettle();
      expect(find.text('Ответ 1'), findsNothing);
      expect(find.text('Ответ 2'), findsOneWidget);
      expect(reports, [
        {1},
      ]);
    });

    testWidgets('multiple-open: both stay open', (tester) async {
      await pumpAction(
        tester,
        const DsAccordionList(
          items: items,
          mode: DsAccordionListMode.multiple,
        ),
        width: 600,
        layout: _at(560),
      );
      await tester.tap(find.text('Вопрос 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Вопрос 3'));
      await tester.pumpAndSettle();
      expect(find.text('Ответ 1'), findsOneWidget);
      expect(find.text('Ответ 3'), findsOneWidget);
      await tester.tap(find.text('Вопрос 1'));
      await tester.pumpAndSettle();
      expect(find.text('Ответ 1'), findsNothing);
      expect(find.text('Ответ 3'), findsOneWidget);
    });

    testWidgets('an item inserted above an open one keeps it open', (
      tester,
    ) async {
      final reports = <Set<int>>[];
      Widget list(List<DsAccordionItem> items) => DsAccordionList(
        items: items,
        initiallyExpanded: const {0},
        onExpansionChanged: reports.add,
      );
      const a = DsAccordionItem(
        id: 'a',
        title: 'Вопрос A',
        content: Text('Ответ A'),
      );
      const b = DsAccordionItem(
        id: 'b',
        title: 'Вопрос B',
        content: Text('Ответ B'),
      );
      await pumpAction(tester, list(const [a]), width: 600, layout: _at(560));
      expect(find.text('Ответ A'), findsOneWidget);
      await pumpAction(
        tester,
        list(const [b, a]),
        width: 600,
        layout: _at(560),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ответ A'), findsOneWidget);
      expect(find.text('Ответ B'), findsNothing);
      // A is now second: the parent hears the new position.
      expect(reports, [
        {1},
      ]);
    });

    testWidgets('switching to single mode keeps one open and reports it', (
      tester,
    ) async {
      final reports = <Set<int>>[];
      Widget list(DsAccordionListMode mode) => DsAccordionList(
        items: items,
        mode: mode,
        initiallyExpanded: const {0, 2},
        onExpansionChanged: reports.add,
      );
      await pumpAction(
        tester,
        list(DsAccordionListMode.multiple),
        width: 600,
        layout: _at(560),
      );
      expect(find.text('Ответ 1'), findsOneWidget);
      expect(find.text('Ответ 3'), findsOneWidget);
      await pumpAction(
        tester,
        list(DsAccordionListMode.single),
        width: 600,
        layout: _at(560),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ответ 1'), findsOneWidget);
      expect(find.text('Ответ 3'), findsNothing);
      expect(reports, [
        {0},
      ]);
    });

    testWidgets('disabled list ignores input', (tester) async {
      await pumpAction(
        tester,
        const DsAccordionList(items: items, enabled: false),
        width: 600,
        layout: _at(560),
      );
      expect(find.byType(Opacity), findsNWidgets(3));
      await tester.tap(find.text('Вопрос 1'));
      await tester.pumpAndSettle();
      expect(find.text('Ответ 1'), findsNothing);
    });
  });
}
