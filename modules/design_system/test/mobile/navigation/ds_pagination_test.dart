import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';

/// Pumps [home] in a themed app of [width] × 800 with the given media.
Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  double width = 440,
  double textScale = 1,
  double top = 0,
  double bottom = 0,
  double keyboard = 0,
  bool reduceMotion = false,
  TextDirection direction = TextDirection.ltr,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? DsTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          padding: EdgeInsets.only(
            top: top,
            bottom: keyboard > 0 ? 0 : bottom,
          ),
          viewPadding: EdgeInsets.only(top: top, bottom: bottom),
          viewInsets: EdgeInsets.only(bottom: keyboard),
          disableAnimations: reduceMotion,
        ),
        child: Directionality(
          textDirection: direction,
          child: app ?? const SizedBox.shrink(),
        ),
      ),
      home: home,
    ),
  );
}

Finder _iconButton(String label) => find.byWidgetPredicate(
  (w) => w is DsIconButton && w.semanticLabel == label,
);

FocusNode? _focusNodeOf(WidgetTester tester, String label) =>
    tester.widget<DsIconButton>(_iconButton(label)).focusNode;

void _focusButton(WidgetTester tester, String label) =>
    _focusNodeOf(tester, label)?.requestFocus();

bool _buttonHasFocus(WidgetTester tester, String label) =>
    _focusNodeOf(tester, label)?.hasPrimaryFocus ?? false;

/// Focus is on the pagination itself or one of its buttons.
bool _paginationHasFocus(WidgetTester tester) =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<DsPagination>() !=
    null;

void main() {
  usePackageAssets();

  group('DsPagination', () {
    Future<List<int>> pumpPagination(
      WidgetTester tester,
      int index, {
      bool loading = false,
      bool enabled = true,
      TextDirection direction = TextDirection.ltr,
    }) async {
      final calls = <int>[];
      await _pump(
        tester,
        Scaffold(
          body: DsPagination(
            currentIndex: index,
            pageCount: 12,
            onChanged: calls.add,
            loading: loading,
            enabled: enabled,
          ),
        ),
        width: 408,
        direction: direction,
      );
      return calls;
    }

    DsIconButton button(WidgetTester tester, String label) =>
        tester.widget<DsIconButton>(
          find.byWidgetPredicate(
            (w) => w is DsIconButton && w.semanticLabel == label,
          ),
        );

    testWidgets('first / middle / last', (tester) async {
      var calls = await pumpPagination(tester, 0);
      expect(find.text('Page 1 of 12'), findsOneWidget);
      expect(button(tester, 'Previous page').onPressed, isNull);
      await tester.tap(find.bySemanticsLabel('Next page'));
      expect(calls, [1]);

      calls = await pumpPagination(tester, 5);
      await tester.tap(find.bySemanticsLabel('Previous page'));
      await tester.tap(find.bySemanticsLabel('Next page'));
      expect(calls, [4, 6]);

      await pumpPagination(tester, 11);
      expect(button(tester, 'Next page').onPressed, isNull);
      expect(button(tester, 'Previous page').onPressed, isNotNull);
    });

    testWidgets('loading: both disabled and a progress', (tester) async {
      await pumpPagination(tester, 5, loading: true);
      expect(button(tester, 'Previous page').onPressed, isNull);
      expect(button(tester, 'Next page').onPressed, isNull);
      expect(find.byType(DsProgress), findsOneWidget);
      expect(tester.getSize(find.byType(DsProgress)).height, 4);
    });

    testWidgets('disabled: buttons off, label at 38 %, keys ignored', (
      tester,
    ) async {
      final calls = <int>[];
      Future<void> pumpAt({required bool enabled}) => _pump(
        tester,
        Scaffold(
          body: DsPagination(
            currentIndex: 5,
            pageCount: 12,
            onChanged: calls.add,
            enabled: enabled,
          ),
        ),
        width: 408,
      );
      await pumpAt(enabled: true);
      _focusButton(tester, 'Next page');
      await tester.pump();
      await pumpAt(enabled: false);
      await tester.pump();
      expect(button(tester, 'Next page').onPressed, isNull);
      final color = tester.widget<Text>(find.text('Page 6 of 12')).style?.color;
      expect(color?.a, closeTo(DsState.disabledContent, 0.01));
      // Focus stayed inside the pagination, which ignores the keys.
      expect(_paginationHasFocus(tester), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      expect(calls, isEmpty);
    });

    testWidgets('keyboard: arrows, End then Home; mirrored in RTL', (
      tester,
    ) async {
      var calls = await pumpPagination(tester, 5);
      _focusButton(tester, 'Next page');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(calls, [6, 4, 11, 0]);

      calls = await pumpPagination(tester, 5, direction: TextDirection.rtl);
      _focusButton(tester, 'Next page');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      expect(calls, [6]);
    });

    testWidgets('keys that change nothing are ignored', (tester) async {
      final calls = <int>[];
      final bubbled = <LogicalKeyboardKey>[];
      await _pump(
        tester,
        Scaffold(
          body: Focus(
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent) bubbled.add(event.logicalKey);
              return KeyEventResult.ignored;
            },
            child: DsPagination(
              currentIndex: 0,
              pageCount: 12,
              onChanged: calls.add,
            ),
          ),
        ),
        width: 408,
      );
      _focusButton(tester, 'Next page');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      expect(bubbled, [LogicalKeyboardKey.home, LogicalKeyboardKey.keyA]);
      expect(calls, [11]);
    });

    testWidgets('focus moves to the other button at the last page', (
      tester,
    ) async {
      Future<void> pumpAt(int index, {bool loading = false}) => _pump(
        tester,
        Scaffold(
          body: DsPagination(
            currentIndex: index,
            pageCount: 12,
            onChanged: (_) {},
            loading: loading,
          ),
        ),
        width: 408,
      );
      await pumpAt(10);
      _focusButton(tester, 'Next page');
      await tester.pump();
      await pumpAt(11);
      await tester.pump();
      expect(_buttonHasFocus(tester, 'Previous page'), isTrue);

      await pumpAt(11, loading: true);
      await tester.pump();
      expect(_paginationHasFocus(tester), isTrue);
    });

    testWidgets('loading: keys ignored', (tester) async {
      final calls = <int>[];
      Future<void> pumpAt({required bool loading}) => _pump(
        tester,
        Scaffold(
          body: DsPagination(
            currentIndex: 5,
            pageCount: 12,
            onChanged: calls.add,
            loading: loading,
          ),
        ),
        width: 408,
      );
      await pumpAt(loading: false);
      _focusButton(tester, 'Previous page');
      await tester.pump();
      await pumpAt(loading: true);
      await tester.pump();
      expect(_paginationHasFocus(tester), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(calls, isEmpty);
    });

    testWidgets('label is a live region; 408 when unbounded', (tester) async {
      await pumpPagination(tester, 1);
      expect(
        tester
            .widget<Semantics>(
              find
                  .ancestor(
                    of: find.text('Page 2 of 12'),
                    matching: find.byType(Semantics),
                  )
                  .first,
            )
            .properties
            .liveRegion,
        isTrue,
      );
      await _pump(
        tester,
        Scaffold(
          body: Row(
            children: [
              DsPagination(currentIndex: 0, pageCount: 3, onChanged: (_) {}),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(DsPagination)).width,
        DsSize.scaffoldDefaultWidth,
      );
    });
  });
}
