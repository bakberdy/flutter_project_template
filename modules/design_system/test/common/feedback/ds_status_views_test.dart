import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/feedback/internal/ds_answer_page_status_symbol.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_illustration.dart';
import '../actions/support/action_harness.dart';

const _title = 'Пока нет записей';
const _description = 'Попробуй изменить дату или выбрать другие категории.';
const _details = 'Дополнительная информация';
const _primary = 'Повторить';
const _secondary = 'На главную';
const _long =
    'Не удалось загрузить данные профиля, потому что соединение с сервером '
    'прервалось во время отправки запроса, попробуйте ещё раз позже';

/// Lets a full-screen page take the whole test window.
class _FullScreen extends StatelessWidget {
  const _FullScreen(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Asks for reduced motion below it.
class _ReducedMotion extends StatelessWidget {
  const _ReducedMotion(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child,
  );
}

/// Resizes the test window to [size] and lays the tree out again.
Future<void> _resize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  await tester.pump();
}

bool _isHeader(WidgetTester tester, String text) => tester
    .getSemantics(find.text(text))
    .getSemanticsData()
    .flagsCollection
    .isHeader;

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Material).first).dsColors;

DsIllustration _illustration(WidgetTester tester) =>
    tester.widget<DsIllustration>(find.byType(DsIllustration));

TextStyle? _style(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style;

void main() {
  useFakeIllustration();

  group('DsStateView', () {
    for (final (name, scene) in [
      ('first', const FakeIllustration()),
      (
        'second',
        const FakeIllustration(
          'packages/design_system/assets/icons/ds/arrow_back.svg',
        ),
      ),
    ]) {
      testWidgets('$name scene: 160 x 120, texts, action', (
        tester,
      ) async {
        var taps = 0;
        await pumpAction(
          tester,
          DsStateView(
            illustration: scene,
            title: _title,
            description: _description,
            actionLabel: _primary,
            onAction: () => taps++,
          ),
          width: 358,
          layout: (child) => Column(children: [child]),
        );
        final scheme = _scheme(tester);
        final text = tester.element(find.text(_title)).dsText;

        expect(_illustration(tester).art, scene);
        expect(
          tester.getSize(find.byType(DsIllustration)),
          const Size(160, 120),
        );
        expect(_style(tester, _title)?.fontSize, text.titleLarge?.fontSize);
        expect(_style(tester, _title)?.color, scheme.onSurface);
        expect(
          _style(tester, _description)?.fontSize,
          text.bodyMedium?.fontSize,
        );
        expect(_style(tester, _description)?.color, scheme.onSurfaceVariant);

        final button = tester.widget<DsButton>(find.byType(DsButton));
        expect(button.type, DsButtonType.primary);
        expect(button.size, DsButtonSize.medium);
        // Padding 24 on both sides of the 358 view.
        expect(tester.getSize(find.byType(DsButton)).width, 358 - 48);
        await tester.tap(find.text(_primary));
        expect(taps, 1);

        // Gap 16 between illustration, title, description and action.
        final illustrationBottom = tester
            .getRect(find.byType(DsIllustration))
            .bottom;
        expect(tester.getRect(find.text(_title)).top, illustrationBottom + 16);
        expect(tester.getRect(find.byType(DsIllustration)).top, 24);
      });
    }

    testWidgets('gaps 16, padding 24 at the bottom, title is a heading', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsStateView(
          illustration: fakeIllustration,
          title: _title,
          description: _description,
          actionLabel: _primary,
          onAction: _noop,
        ),
        width: 358,
        layout: (child) => Column(children: [child]),
      );
      final title = tester.getRect(find.text(_title));
      final description = tester.getRect(find.text(_description));
      final button = tester.getRect(find.byType(DsButton));
      expect(description.top - title.bottom, 16);
      expect(button.top - description.bottom, 16);
      expect(
        tester.getRect(find.byType(DsStateView)).bottom - button.bottom,
        24,
      );
      expect(_isHeader(tester, _title), isTrue);
      handle.dispose();
    });

    testWidgets('expandAction false: the action hugs its label, centred', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsStateView(
          illustration: fakeIllustration,
          title: _title,
          description: _description,
          actionLabel: _primary,
          onAction: _noop,
          expandAction: false,
        ),
        width: 800,
        layout: (child) => Column(children: [child]),
      );
      final view = tester.getRect(find.byType(DsStateView));
      final button = tester.getRect(find.byType(DsButton));
      expect(button.width, lessThan(view.width / 2));
      expect(button.center.dx, closeTo(view.center.dx, 0.5));
    });

    test('an action label needs its callback', () {
      expect(
        () => DsStateView(
          illustration: fakeIllustration,
          title: _title,
          description: _description,
          actionLabel: _primary,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('a 390 x 500 window: no overflow', (tester) async {
      await pumpAction(
        tester,
        const SingleChildScrollView(
          child: DsStateView(
            illustration: fakeIllustration,
            title: _long,
            description: _long,
            actionLabel: _primary,
            onAction: _noop,
          ),
        ),
        width: 390,
      );
      await _resize(tester, const Size(390, 500));
      expect(tester.takeException(), isNull);
    });

    testWidgets('no action label hides the action', (tester) async {
      await pumpAction(
        tester,
        const DsStateView(
          illustration: fakeIllustration,
          title: _title,
          description: _description,
        ),
      );
      expect(find.byType(DsButton), findsNothing);
    });

    testWidgets(
      'action loading keeps the view and puts the button in loading',
      (
        tester,
      ) async {
        await pumpAction(
          tester,
          const DsStateView(
            illustration: fakeIllustration,
            title: _title,
            description: _description,
            actionLabel: _primary,
            onAction: _noop,
            actionLoading: true,
          ),
        );
        expect(find.text(_title), findsOneWidget);
        expect(
          tester.widget<DsButton>(find.byType(DsButton)).loading,
          isTrue,
        );
      },
    );

    testWidgets('an illustration swap replaces the type default', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsStateView(
          illustration: fakeIllustration,
          title: _title,
          description: _description,
        ),
      );
      expect(_illustration(tester).art, fakeIllustration);
    });

    testWidgets('the illustration is decorative', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsStateView(
          illustration: fakeIllustration,
          title: _title,
          description: _description,
        ),
      );
      expect(_illustration(tester).semanticLabel, isNull);
      expect(find.bySemanticsLabel(_title), findsOneWidget);
      handle.dispose();
    });

    testWidgets('unbounded width falls back to 358', (tester) async {
      await pumpAction(
        tester,
        const SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DsStateView(
            illustration: fakeIllustration,
            title: _title,
            description: _description,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(DsStateView)).width, 358);
    });

    for (final (width, scale) in [(320.0, 2.0), (1440.0, 1.0)]) {
      testWidgets('$width wide at text scale $scale: no overflow', (
        tester,
      ) async {
        await pumpAction(
          tester,
          const SingleChildScrollView(
            child: DsStateView(
              illustration: fakeIllustration,
              title: _long,
              description: _long,
              actionLabel: _long,
              onAction: _noop,
            ),
          ),
          width: width,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(find.text(_long), findsNWidgets(3));
      });
    }
  });

  group('DsAnswerPage', () {
    for (final status in [
      DsAnswerPageStatus.success,
      DsAnswerPageStatus.error,
      DsAnswerPageStatus.empty,
      DsAnswerPageStatus.offline,
    ]) {
      testWidgets('${status.name}: heading, actions at bottom', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        var primary = 0;
        var secondary = 0;
        await pumpAction(
          tester,
          DsAnswerPage(
            status: status,
            illustration: fakeIllustration,
            title: _title,
            description: _description,
            primaryActionLabel: _primary,
            onPrimaryAction: () => primary++,
            secondaryActionLabel: _secondary,
            onSecondaryAction: () => secondary++,
          ),
          width: 390,
          layout: _FullScreen.new,
        );
        final scheme = _scheme(tester);
        final text = tester.element(find.text(_title)).dsText;

        expect(_illustration(tester).art, fakeIllustration);
        expect(
          tester.getSize(find.byType(DsIllustration)),
          const Size(240, 180),
        );
        expect(_illustration(tester).semanticLabel, isNull);
        expect(find.byType(DsAnswerPageStatusSymbol), findsNothing);
        expect(_style(tester, _title)?.fontSize, text.headlineSmall?.fontSize);
        expect(_style(tester, _title)?.color, scheme.onSurface);
        expect(
          _style(tester, _description)?.fontSize,
          text.bodyLarge?.fontSize,
        );
        expect(_style(tester, _description)?.color, scheme.onSurfaceVariant);
        expect(find.text(_details), findsNothing);
        expect(_isHeader(tester, _title), isTrue);

        final buttons = tester
            .widgetList<DsButton>(find.byType(DsButton))
            .toList();
        expect(buttons.map((button) => button.type), [
          DsButtonType.primary,
          DsButtonType.text,
        ]);
        // Actions at the bottom: 24 from the bottom of the 800 viewport,
        // across the width minus 24 on each side, gap 8.
        final primaryRect = tester.getRect(find.byType(DsButton).first);
        final secondaryRect = tester.getRect(find.byType(DsButton).last);
        expect(secondaryRect.bottom, 800 - 24);
        expect(secondaryRect.top - primaryRect.bottom, 8);
        expect(primaryRect.width, 390 - 48);

        await tester.tap(find.text(_primary));
        await tester.tap(find.text(_secondary));
        expect((primary, secondary), (1, 1));

        expect(
          tester
              .widget<Material>(
                find
                    .descendant(
                      of: find.byType(DsAnswerPage),
                      matching: find.byType(Material),
                    )
                    .first,
              )
              .color,
          scheme.surface,
        );
        handle.dispose();
      });
    }

    testWidgets('on a wide screen the content and the actions are centred', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.error,
          illustration: fakeIllustration,
          title: _title,
          description: _description,
          primaryActionLabel: _primary,
          onPrimaryAction: _noop,
        ),
        width: 900,
        layout: _FullScreen.new,
      );
      expect(tester.getCenter(find.text(_title)).dx, 450);
      expect(tester.getCenter(find.byType(DsButton)).dx, 450);
    });

    testWidgets('details show in body/small when given', (tester) async {
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.success,
          illustration: fakeIllustration,
          title: _title,
          description: _description,
          details: _details,
        ),
        layout: _FullScreen.new,
      );
      final text = tester.element(find.text(_title)).dsText;
      expect(_style(tester, _details)?.fontSize, text.bodySmall?.fontSize);
      expect(_style(tester, _details)?.color, _scheme(tester).onSurfaceVariant);
      expect(find.byType(DsButton), findsNothing);
    });

    testWidgets('primary action loading puts only its button in loading', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.error,
          illustration: fakeIllustration,
          title: _title,
          description: _description,
          primaryActionLabel: _primary,
          onPrimaryAction: _noop,
          primaryActionLoading: true,
          secondaryActionLabel: _secondary,
          onSecondaryAction: _noop,
        ),
        layout: _FullScreen.new,
      );
      final buttons = tester.widgetList<DsButton>(find.byType(DsButton));
      expect(buttons.map((b) => b.loading), [true, false]);
      expect(find.text(_title), findsOneWidget);
    });

    testWidgets('only a secondary action shows the text button alone', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.empty,
          illustration: fakeIllustration,
          title: _title,
          description: _description,
          secondaryActionLabel: _secondary,
          onSecondaryAction: _noop,
        ),
        layout: _FullScreen.new,
      );
      expect(
        tester.widget<DsButton>(find.byType(DsButton)).type,
        DsButtonType.text,
      );
    });

    testWidgets('loading: turning symbol, no actions, live region', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.loading,
          title: _title,
          description: _description,
        ),
        layout: _FullScreen.new,
      );
      expect(find.byType(DsIllustration), findsNothing);
      expect(find.byType(DsButton), findsNothing);
      expect(
        tester.getSize(find.byType(DsAnswerPageStatusSymbol)),
        const Size(64, 64),
      );
      final icon = tester.widget<DsIcon>(
        find.descendant(
          of: find.byType(DsAnswerPageStatusSymbol),
          matching: find.byType(DsIcon),
        ),
      );
      expect(icon.icon, DsIcons.statusLoading);
      expect(icon.size, 56);
      expect(icon.color, _scheme(tester).primary);

      double angle() => tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(DsAnswerPageStatusSymbol),
              matching: find.byType(Transform),
            ),
          )
          .transform
          .storage[1];
      final before = angle();
      await tester.pump(const Duration(milliseconds: 300));
      expect(angle(), isNot(before));

      final live = find.ancestor(
        of: find.text(_title),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && (widget.properties.liveRegion ?? false),
        ),
      );
      expect(live, findsOneWidget);
      expect(
        tester
            .getSemantics(live)
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('loading stands still under reduced motion', (tester) async {
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.loading,
          title: _title,
          description: _description,
        ),
        layout: _ReducedMotion.new,
      );
      Matrix4 transform() => tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(DsAnswerPageStatusSymbol),
              matching: find.byType(Transform),
            ),
          )
          .transform;
      final before = transform();
      await tester.pump(const Duration(milliseconds: 300));
      expect(transform(), before);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('an illustration swap replaces the status default', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.success,
          illustration: fakeIllustration,
          title: _title,
          description: _description,
        ),
        layout: _FullScreen.new,
      );
      expect(_illustration(tester).art, fakeIllustration);
    });

    testWidgets('gaps: illustration to texts 24, between texts 12', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.success,
          illustration: fakeIllustration,
          title: _title,
          description: _description,
          details: _details,
        ),
        layout: _FullScreen.new,
      );
      final illustration = tester.getRect(find.byType(DsIllustration));
      final title = tester.getRect(find.text(_title));
      final description = tester.getRect(find.text(_description));
      final details = tester.getRect(find.text(_details));
      expect(title.top - illustration.bottom, 24);
      expect(description.top - title.bottom, 12);
      expect(details.top - description.bottom, 12);
    });

    for (final withActions in [true, false]) {
      testWidgets(
        'content centred above the ${withActions ? 'actions' : 'bottom'}',
        (tester) async {
          await pumpAction(
            tester,
            DsAnswerPage(
              status: DsAnswerPageStatus.error,
              illustration: fakeIllustration,
              title: _title,
              description: _description,
              primaryActionLabel: withActions ? _primary : null,
              onPrimaryAction: withActions ? _noop : null,
            ),
            width: 390,
            layout: _FullScreen.new,
          );
          final top = tester.getRect(find.byType(DsIllustration)).top;
          final bottom = tester.getRect(find.text(_description)).bottom;
          // Free space over the content equals the space under it, down to
          // the actions (with their 24 gap) or to the bottom padding.
          final limit = withActions
              ? tester.getRect(find.byType(DsButton)).top - 24
              : 800 - 24;
          expect(top - 24, moreOrLessEquals(limit - bottom, epsilon: 0.5));
          if (withActions) {
            expect(tester.getRect(find.byType(DsButton)).bottom, 800 - 24);
          }
        },
      );
    }

    testWidgets('a 390 x 500 window scrolls, no overflow', (tester) async {
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.offline,
          illustration: fakeIllustration,
          title: _long,
          description: _long,
          primaryActionLabel: _primary,
          onPrimaryAction: _noop,
          secondaryActionLabel: _secondary,
          onSecondaryAction: _noop,
        ),
        width: 390,
        layout: _FullScreen.new,
      );
      await _resize(tester, const Size(390, 500));
      expect(tester.takeException(), isNull);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -10000),
      );
      await tester.pumpAndSettle();
      expect(find.text(_secondary).hitTestable(), findsOneWidget);
    });

    for (final (name, layout) in [
      (
        'a Column',
        (Widget child) => SingleChildScrollView(
          child: Column(children: [child]),
        ),
      ),
      ('a ListView', (Widget child) => ListView(children: [child])),
    ]) {
      testWidgets('in $name (unbounded height) it is as tall as its content', (
        tester,
      ) async {
        await pumpAction(
          tester,
          const DsAnswerPage(
            status: DsAnswerPageStatus.error,
            illustration: fakeIllustration,
            title: _title,
            description: _description,
            primaryActionLabel: _primary,
            onPrimaryAction: _noop,
          ),
          layout: layout,
        );
        expect(tester.takeException(), isNull);
        final height = tester.getSize(find.byType(DsAnswerPage)).height;
        expect(height, lessThan(800));
        expect(find.text(_primary), findsOneWidget);
      });
    }

    testWidgets('the result is announced when loading ends', (tester) async {
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.loading,
          title: 'Загрузка',
          description: _description,
        ),
        layout: _FullScreen.new,
      );
      expect(tester.takeAnnouncements(), isEmpty);
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.success,
          illustration: fakeIllustration,
          title: _title,
          description: _description,
        ),
        layout: _FullScreen.new,
      );
      final announcements = tester.takeAnnouncements();
      expect(announcements, hasLength(1));
      expect(announcements.single.message, '$_title. $_description');

      // A result shown directly, or one result after another, is not
      // announced again.
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.error,
          illustration: fakeIllustration,
          title: _title,
          description: _description,
        ),
        layout: _FullScreen.new,
      );
      expect(tester.takeAnnouncements(), isEmpty);
    });

    test('an action label needs its callback', () {
      expect(
        () => DsAnswerPage(
          status: DsAnswerPageStatus.error,
          illustration: fakeIllustration,
          title: _title,
          description: _description,
          primaryActionLabel: _primary,
        ),
        throwsAssertionError,
      );
      expect(
        () => DsAnswerPage(
          status: DsAnswerPageStatus.error,
          illustration: fakeIllustration,
          title: _title,
          description: _description,
          secondaryActionLabel: _secondary,
        ),
        throwsAssertionError,
      );
    });

    test('loading rejects an illustration', () {
      expect(
        () => DsAnswerPage(
          status: DsAnswerPageStatus.loading,
          title: _title,
          description: _description,
          illustration: fakeIllustration,
        ),
        throwsAssertionError,
      );
    });

    test('loading rejects actions', () {
      expect(
        () => DsAnswerPage(
          status: DsAnswerPageStatus.loading,
          title: _title,
          description: _description,
          primaryActionLabel: _primary,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('content is at most 480 wide at 1440', (tester) async {
      await pumpAction(
        tester,
        const DsAnswerPage(
          status: DsAnswerPageStatus.error,
          illustration: fakeIllustration,
          title: _long,
          description: _long,
          primaryActionLabel: _primary,
          onPrimaryAction: _noop,
        ),
        width: 1440,
        layout: _FullScreen.new,
      );
      expect(tester.getSize(find.text(_long).first).width, 480);
      expect(tester.getSize(find.byType(DsButton)).width, 480);
      expect(tester.getCenter(find.byType(DsButton)).dx, 720);
    });

    for (final (width, scale) in [(320.0, 2.0), (1440.0, 2.0)]) {
      testWidgets('$width wide at text scale $scale scrolls, no overflow', (
        tester,
      ) async {
        await pumpAction(
          tester,
          const DsAnswerPage(
            status: DsAnswerPageStatus.offline,
            illustration: fakeIllustration,
            title: _long,
            description: _long,
            details: _long,
            primaryActionLabel: _long,
            onPrimaryAction: _noop,
            secondaryActionLabel: _secondary,
            onSecondaryAction: _noop,
          ),
          width: width,
          textScale: scale,
          layout: _FullScreen.new,
        );
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -10000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text(_secondary).hitTestable(), findsOneWidget);
      });
    }
  });
}

void _noop() {}
