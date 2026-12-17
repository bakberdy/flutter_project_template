import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/feedback/internal/ds_snackbar_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

const _message = 'Сообщение об операции';
const _undo = 'Отменить';

/// Pumps a themed app of [width] whose scaffold shows a button that calls
/// [show] with its context.
Future<void> _pumpHost(
  WidgetTester tester,
  void Function(BuildContext context) show, {
  double width = 390,
  double textScale = 1,
  bool accessibleNavigation = false,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      locale: const Locale('en'),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          accessibleNavigation: accessibleNavigation,
        ),
        child: app ?? const SizedBox.shrink(),
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: GestureDetector(
              onTap: () => show(context),
              child: const Text('show'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _show(WidgetTester tester) async {
  await tester.tap(find.text('show'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

final _surface = find.descendant(
  of: find.byType(DsSnackbarView),
  matching: find.byType(DecoratedBox),
);

Rect _surfaceRect(WidgetTester tester) => tester.getRect(_surface.first);

void main() {
  testWidgets('mobile: fills the width with 16 margins, no close', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: _message),
    );
    await _show(tester);
    final rect = _surfaceRect(tester);
    expect(rect.left, 16);
    expect(rect.right, 390 - 16);
    expect(rect.height, DsSize.snackbar);
    expect(800 - rect.bottom, 16);
    expect(find.bySemanticsLabel('Close'), findsNothing);
    final decoration =
        tester.widget<DecoratedBox>(_surface.first).decoration
            as ShapeDecoration;
    final context = tester.element(_surface.first);
    expect(decoration.color, context.dsColors.inverseSurface);
    expect(decoration.shadows, context.dsElevations.level3);
    expect(
      (decoration.shape as RoundedRectangleBorder).borderRadius,
      DsShape.radiusMedium,
    );
  });

  testWidgets('mobile is at most 720 wide, centred', (tester) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: _message),
      width: 820,
    );
    await _show(tester);
    final rect = _surfaceRect(tester);
    expect(rect.width, DsSize.snackbarMaxWidthMobile);
    expect(rect.center.dx, 410);
  });

  testWidgets('desktop: 560 wide at the bottom start, 24 from the edges', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: _message),
      width: 1280,
    );
    await _show(tester);
    final rect = _surfaceRect(tester);
    expect(rect.left, 24);
    expect(rect.width, DsSize.snackbarMaxWidthDesktop);
    expect(800 - rect.bottom, 24);
    expect(find.bySemanticsLabel('Close'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(DsSnackbarView), findsNothing);
  });

  testWidgets('desktop shows no close with an action', (tester) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(
        context,
        message: _message,
        actionLabel: _undo,
        onAction: () {},
      ),
      width: 1280,
    );
    await _show(tester);
    expect(find.bySemanticsLabel('Close'), findsNothing);
    expect(find.text(_undo), findsOneWidget);
  });

  for (final tone in DsSnackbarTone.values) {
    testWidgets('${tone.name}: Inverse Surface, tone in the icon only', (
      tester,
    ) async {
      await _pumpHost(
        tester,
        (context) => DsSnackbar.show(context, message: _message, tone: tone),
      );
      await _show(tester);
      final context = tester.element(find.byType(DsSnackbarView));
      final scheme = context.dsColors;
      final icons = tester.widgetList<DsIcon>(
        find.descendant(
          of: find.byType(DsSnackbarView),
          matching: find.byType(DsIcon),
        ),
      );
      if (tone == DsSnackbarTone.neutral) {
        expect(icons, isEmpty);
      } else {
        expect(icons.single.icon, tone.icon);
        expect(icons.single.color, switch (tone) {
          DsSnackbarTone.neutral ||
          DsSnackbarTone.success => scheme.onInverseSurface,
          DsSnackbarTone.info => scheme.inversePrimary,
          DsSnackbarTone.warning => scheme.tertiaryContainer,
          DsSnackbarTone.error => scheme.errorContainer,
        });
      }
      expect(
        tester.widget<Text>(find.text(_message)).style?.color,
        scheme.onInverseSurface,
      );
    });
  }

  testWidgets('two lines are 64 high; longer messages wrap in full', (
    tester,
  ) async {
    const twoLines = '$_message, $_message';
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: twoLines),
    );
    await _show(tester);
    // Two `body/medium` lines of 20.
    expect(tester.getSize(find.text(twoLines)).height, 40);
    // Figma `Mobile/Snackbar` two-line height.
    expect(_surfaceRect(tester).height, 64);

    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: longLabel),
    );
    await _show(tester);
    expect(tester.widget<Text>(find.text(longLabel)).maxLines, isNull);
    expect(isEllipsized(tester, longLabel), isFalse);
    expect(_surfaceRect(tester).height, greaterThan(64));
  });

  testWidgets('the action stays inline, or stacks when it does not fit', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(
        context,
        message: 'Ок',
        actionLabel: 'Да',
        onAction: () {},
      ),
      width: 1280,
    );
    await _show(tester);
    expect(
      tester.getCenter(find.text('Да')).dy,
      tester.getCenter(find.text('Ок')).dy,
    );

    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(
        context,
        message: _message,
        actionLabel: 'Отменить последнее действие',
        onAction: () {},
      ),
    );
    await _show(tester);
    final action = tester.getRect(find.text('Отменить последнее действие'));
    expect(action.top, greaterThan(tester.getRect(find.text(_message)).bottom));
    expect(_surfaceRect(tester).right - action.right, greaterThan(8));
  });

  testWidgets('the action runs and closes the snackbar', (tester) async {
    var undone = 0;
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(
        context,
        message: _message,
        actionLabel: _undo,
        onAction: () => undone++,
      ),
    );
    await _show(tester);
    final label = tester.widget<Text>(find.text(_undo));
    expect(
      label.style?.color,
      tester.element(find.text(_undo)).dsColors.tertiaryContainer,
    );
    await tester.tap(find.text(_undo));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.byType(DsSnackbarView), findsNothing);
  });

  testWidgets('dismisses itself after 4 s, 6 s with an action', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: _message),
    );
    await _show(tester);
    await tester.pump(const Duration(milliseconds: 3500));
    expect(find.byType(DsSnackbarView), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.byType(DsSnackbarView), findsNothing);

    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(
        context,
        message: _message,
        actionLabel: _undo,
        onAction: () {},
      ),
    );
    await _show(tester);
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(DsSnackbarView), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(find.byType(DsSnackbarView), findsNothing);
  });

  testWidgets('with a screen reader, a snackbar with an action waits', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(
        context,
        message: _message,
        actionLabel: _undo,
        onAction: () {},
      ),
      accessibleNavigation: true,
    );
    await _show(tester);
    await tester.pump(const Duration(seconds: 30));
    expect(find.byType(DsSnackbarView), findsOneWidget);
    // Persistent: Close is offered on mobile too.
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(DsSnackbarView), findsNothing);
  });

  testWidgets('a persistent snackbar draws no frozen timer', (tester) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(
        context,
        message: _message,
        actionLabel: _undo,
        onAction: () {},
        showTimer: true,
      ),
      accessibleNavigation: true,
    );
    await _show(tester);
    expect(
      find.descendant(
        of: find.byType(DsSnackbarView),
        matching: find.byType(FractionallySizedBox),
      ),
      findsNothing,
    );
  });

  testWidgets('the timer pauses while focus is inside', (tester) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(
        context,
        message: _message,
        actionLabel: _undo,
        onAction: () {},
      ),
    );
    await _show(tester);
    final focus = Focus.of(tester.element(find.text(_undo)))..requestFocus();
    await tester.pump();
    await tester.pump(const Duration(seconds: 20));
    expect(find.byType(DsSnackbarView), findsOneWidget);
    focus.unfocus();
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.byType(DsSnackbarView), findsNothing);
  });

  testWidgets('the timer pauses while the snackbar is pressed', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: _message),
    );
    await _show(tester);
    final press = await tester.startGesture(
      tester.getCenter(find.text(_message)),
    );
    await tester.pump(const Duration(seconds: 10));
    expect(find.byType(DsSnackbarView), findsOneWidget);
    await press.up();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(DsSnackbarView), findsNothing);
  });

  testWidgets('the layout follows a resize across 840', (tester) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: _message),
    );
    await _show(tester);
    expect(_surfaceRect(tester).width, 390 - 32);
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pump();
    expect(_surfaceRect(tester).left, 24);
    expect(_surfaceRect(tester).width, DsSize.snackbarMaxWidthDesktop);
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
  });

  testWidgets('taps beside the desktop snackbar reach the screen', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: _message),
      width: 1280,
    );
    await _show(tester);
    final material = tester.renderObject(
      find
          .descendant(
            of: find.byType(SnackBar),
            matching: find.byType(Material),
          )
          .first,
    );
    bool hits(Offset position) => tester
        .hitTestOnBinding(position)
        .path
        .any((entry) => entry.target == material);
    final surface = _surfaceRect(tester);
    expect(hits(surface.center), isTrue);
    expect(hits(Offset(1000, surface.center.dy)), isFalse);
  });

  testWidgets('no ScaffoldMessenger: show and hide do nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (context) {
            DsSnackbar.show(context, message: _message);
            DsSnackbar.hide(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop RTL sits at the bottom right', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          DesignSystemLocalizations.delegate,
        ],
        supportedLocales: DesignSystemLocalizations.supportedLocales,
        locale: const Locale('ru'),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: GestureDetector(
                  onTap: () => DsSnackbar.show(context, message: _message),
                  child: const Text('show'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await _show(tester);
    final rect = _surfaceRect(tester);
    expect(rect.right, 1280 - 24);
    expect(rect.width, DsSize.snackbarMaxWidthDesktop);
    expect(800 - rect.bottom, 24);
  });

  testWidgets('a replaced snackbar exits and its action does nothing', (
    tester,
  ) async {
    var count = 0;
    var undone = 0;
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(
        context,
        message: 'Сообщение ${++count}',
        actionLabel: '$_undo $count',
        onAction: () => undone++,
      ),
      width: 1280,
    );
    await _show(tester);
    await tester.tap(find.text('show'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // A is still on screen, playing its exit animation.
    expect(find.text('Сообщение 1'), findsOneWidget);
    await tester.tap(find.text('$_undo 1'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(undone, 0);
    expect(find.text('Сообщение 2'), findsOneWidget);
  });

  testWidgets('the timer counts down and pauses on hover on desktop', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(
        context,
        message: _message,
        actionLabel: _undo,
        onAction: () {},
        showTimer: true,
      ),
      width: 1280,
    );
    await _show(tester);
    final bar = find.descendant(
      of: find.byType(DsSnackbarView),
      matching: find.byType(FractionallySizedBox),
    );
    final start = _factor(tester, bar);
    await tester.pump(const Duration(seconds: 3));
    final half = _factor(tester, bar);
    expect(half, lessThan(start));
    expect(half, closeTo(0.5, 0.1));
    expect(
      tester
          .getSize(
            find.descendant(of: bar, matching: find.byType(ColoredBox)),
          )
          .height,
      DsSize.snackbarTimer,
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(_surfaceRect(tester).center);
    await tester.pump();
    final paused = _factor(tester, bar);
    await tester.pump(const Duration(seconds: 10));
    expect(_factor(tester, bar), paused);
    expect(find.byType(DsSnackbarView), findsOneWidget);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.byType(DsSnackbarView), findsNothing);
  });

  testWidgets('a second show replaces the first', (tester) async {
    var count = 0;
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: 'Сообщение ${++count}'),
    );
    await _show(tester);
    expect(find.text('Сообщение 1'), findsOneWidget);
    await _show(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Сообщение 1'), findsNothing);
    expect(find.text('Сообщение 2'), findsOneWidget);
    // The replaced snackbar's timer does not close the new one early.
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Сообщение 2'), findsOneWidget);
  });

  testWidgets('announced as a live region', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpHost(
      tester,
      (context) => DsSnackbar.show(context, message: _message),
    );
    await _show(tester);
    expect(
      tester.getSemantics(find.text(_message)),
      isA<SemanticsNode>().having(
        _hasLiveRegionAncestor,
        'live region',
        isTrue,
      ),
    );
    handle.dispose();
  });

  testWidgets('hide closes the snackbar on screen', (tester) async {
    BuildContext? host;
    await _pumpHost(tester, (context) {
      host = context;
      DsSnackbar.show(context, message: _message);
    });
    await _show(tester);
    final context = host;
    expect(context, isNotNull);
    if (context == null) return;
    DsSnackbar.hide(context);
    await tester.pumpAndSettle();
    expect(find.byType(DsSnackbarView), findsNothing);
    // Hiding again is harmless.
    DsSnackbar.hide(context);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 1440.0]) {
    testWidgets('no overflow at $width wide with text scale 2', (
      tester,
    ) async {
      await _pumpHost(
        tester,
        (context) => DsSnackbar.show(
          context,
          message: longLabel,
          tone: DsSnackbarTone.error,
          actionLabel: longLabel,
          onAction: () {},
          showTimer: true,
        ),
        width: width,
        textScale: 2,
      );
      await _show(tester);
      expect(tester.takeException(), isNull);
    });
  }
}

bool _hasLiveRegionAncestor(SemanticsNode node) {
  var current = node as SemanticsNode?;
  while (current != null) {
    if (current.flagsCollection.isLiveRegion) return true;
    current = current.parent;
  }
  return false;
}

double _factor(WidgetTester tester, Finder bar) =>
    tester.widget<FractionallySizedBox>(bar).widthFactor ?? 1;
