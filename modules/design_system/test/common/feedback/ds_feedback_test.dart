import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/feedback/internal/ds_linear_progress_painter.dart';
import 'package:design_system/src/common/feedback/internal/ds_ring_painter.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

Widget _stretched(Widget child) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [child],
);

Widget _reducedMotion(Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: _stretched(child),
  ),
);

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Material).first).dsColors;

DsLinearProgressPainter _linearPainter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(DsProgress),
        matching: find.byType(CustomPaint),
      ),
    )
    .map((paint) => paint.painter)
    .whereType<DsLinearProgressPainter>()
    .single;

DsRingPainter _ringPainter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(DsProgress),
        matching: find.byType(CustomPaint),
      ),
    )
    .map((paint) => paint.painter)
    .whereType<DsRingPainter>()
    .single;

SemanticsNode _progressNode(WidgetTester tester) => tester.getSemantics(
  find
      .descendant(
        of: find.byType(DsProgress),
        matching: find.byType(Semantics),
      )
      .first,
);

void main() {
  group('DsProgress', () {
    for (final (input, expected) in [
      (0.0, 0.0),
      (0.5, 0.5),
      (1.0, 1.0),
      (1.7, 1.0),
      (-0.3, 0.0),
    ]) {
      testWidgets('linear $input: fill $expected, value in semantics', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpAction(
          tester,
          DsProgress(value: input, valueLabel: '50%', semanticLabel: 'Фото'),
          layout: _stretched,
        );
        final scheme = _scheme(tester);
        final painter = _linearPainter(tester);
        expect(painter.value, expected);
        expect(painter.color, scheme.primary);
        final track = tester.getRect(
          find.descendant(
            of: find.byType(DsProgress),
            matching: find.byType(DecoratedBox),
          ),
        );
        expect(track.height, DsSize.progressLinear);
        final label = tester.getRect(find.text('50%'));
        expect(label.left - track.right, 12);
        final node = _progressNode(tester);
        expect(node.label, 'Фото');
        expect(node.value, '${(expected * 100).round()}%');
        expect(node.role, SemanticsRole.progressBar);
        expect(node.getSemanticsData().minValue, '0');
        expect(node.getSemanticsData().maxValue, '100');
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    }

    testWidgets('circular: 48 ring with the Figma stroke and sweep', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsProgress(type: DsProgressType.circular, value: 0.5),
      );
      final scheme = _scheme(tester);
      final painter = _ringPainter(tester);
      expect(painter.sweep, 0.5);
      expect(painter.track, scheme.surfaceContainerHighest);
      expect(painter.color, scheme.primary);
      expect(painter.strokeWidth, DsSize.progressCircularIndicatorStroke);
      expect(
        tester.getSize(find.byType(DsProgress)),
        const Size.square(DsSize.progressCircularIndicator),
      );
    });

    testWidgets('indeterminate moves and is a loading indicator', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(tester, const DsProgress(), layout: _stretched);
      final first = _linearPainter(tester).phase;
      await tester.pump(const Duration(milliseconds: 300));
      expect(_linearPainter(tester).phase, isNot(first));
      expect(_linearPainter(tester).value, isNull);
      final node = _progressNode(tester);
      expect(node.role, SemanticsRole.loadingSpinner);
      expect(node.value, isEmpty);
      handle.dispose();

      await pumpAction(
        tester,
        const DsProgress(type: DsProgressType.circular),
      );
      final angle = tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(DsProgress),
              matching: find.byType(Transform),
            ),
          )
          .transform
          .storage[1];
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester
            .widget<Transform>(
              find.descendant(
                of: find.byType(DsProgress),
                matching: find.byType(Transform),
              ),
            )
            .transform
            .storage[1],
        isNot(angle),
      );
    });

    testWidgets('reduced motion shows a still indeterminate frame', (
      tester,
    ) async {
      await pumpAction(tester, const DsProgress(), layout: _reducedMotion);
      expect(_linearPainter(tester).phase, 0.5);
      expect(tester.binding.transientCallbackCount, 0);

      await pumpAction(
        tester,
        const DsProgress(type: DsProgressType.circular),
        layout: _reducedMotion,
      );
      expect(_ringPainter(tester).sweep, greaterThan(0));
      expect(tester.binding.transientCallbackCount, 0);
    });

    for (final (direction, left, right) in [
      (TextDirection.ltr, 0.0, 150.0),
      (TextDirection.rtl, 150.0, 300.0),
    ]) {
      testWidgets('${direction.name}: 0.5 fills $left–$right of 300', (
        tester,
      ) async {
        await pumpAction(
          tester,
          const SizedBox(width: 300, child: DsProgress(value: 0.5)),
          layout: (child) => Directionality(
            textDirection: direction,
            child: Center(child: child),
          ),
        );
        final paint = tester.renderObject(
          find
              .descendant(
                of: find.byType(DsProgress),
                matching: find.byType(CustomPaint),
              )
              .first,
        );
        expect(
          paint,
          paints..rrect(
            rrect: RRect.fromLTRBR(left, 0, right, 8, const Radius.circular(4)),
            color: _scheme(tester).primary,
          ),
        );
      });
    }

    testWidgets('NaN is indeterminate; the default name is "Loading"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsProgress(value: double.nan),
        layout: _stretched,
      );
      expect(tester.takeException(), isNull);
      expect(_linearPainter(tester).value, isNull);
      final node = _progressNode(tester);
      expect(node.role, SemanticsRole.loadingSpinner);
      expect(node.label, 'Loading');
      handle.dispose();
    });

    testWidgets('linear in an unbounded Row is 320 wide', (tester) async {
      await pumpAction(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [DsProgress(value: 0.3)],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(DsProgress)).width,
        DsSize.progressLinearDefaultWidth,
      );
    });
  });

  group('DsSkeleton', () {
    List<Rect> bones(WidgetTester tester) => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(DsSkeleton),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => tester.getRect(find.byWidget(box)))
        .toList();

    testWidgets('Text: two 16 bones, gap 8, Corner/Small, full width', (
      tester,
    ) async {
      await pumpAction(tester, const DsSkeleton(), layout: _stretched);
      final rects = bones(tester);
      expect(rects, hasLength(2));
      expect(rects.map((rect) => rect.height), [16, 16]);
      expect(rects.map((rect) => rect.width), [440, 440]);
      expect(rects[1].top - rects[0].bottom, 8);
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(DsSkeleton),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.borderRadius, DsShape.radiusSmall);
      expect(decoration.color, _scheme(tester).surfaceContainerHighest);
    });

    testWidgets('Avatar: a 48 circle', (tester) async {
      await pumpAction(
        tester,
        const DsSkeleton(type: DsSkeletonType.avatar),
      );
      expect(tester.getSize(find.byType(DsSkeleton)), const Size.square(48));
    });

    testWidgets('Card: media 128 and lines of 280 and 208 at most', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsSkeleton(type: DsSkeletonType.card),
        layout: _stretched,
      );
      var rects = bones(tester);
      expect(rects.map((rect) => rect.height), [128, 16, 16]);
      expect(rects.map((rect) => rect.width), [440, 280, 208]);
      expect(rects[1].top - rects[0].bottom, 8);

      await pumpAction(
        tester,
        const DsSkeleton(type: DsSkeletonType.card),
        width: 200,
        layout: _stretched,
      );
      rects = bones(tester);
      expect(rects.map((rect) => rect.width), [200, 200, 200]);
    });

    testWidgets('hidden from semantics; shimmer runs and stops', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsSkeleton(shimmer: true),
        layout: _stretched,
      );
      expect(
        find.descendant(
          of: find.byType(DsSkeleton),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await pumpAction(
        tester,
        const DsSkeleton(shimmer: true),
        layout: _reducedMotion,
      );
      expect(tester.binding.transientCallbackCount, 0);

      await pumpAction(tester, const DsSkeleton(), layout: _stretched);
      expect(find.byType(ShaderMask), findsNothing);
      handle.dispose();
    });
  });

  testWidgets('skeletons work inside intrinsic layouts', (tester) async {
    await pumpAction(
      tester,
      const IntrinsicWidth(
        child: Column(
          children: [
            DsSkeleton(),
            DsSkeleton(type: DsSkeletonType.card),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await pumpAction(
      tester,
      const IntrinsicHeight(
        child: Row(children: [Expanded(child: DsSkeleton())]),
      ),
      layout: _stretched,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shimmers in a DsShimmerScope share one clock', (
    tester,
  ) async {
    await pumpAction(
      tester,
      const Column(
        children: [
          DsSkeleton(shimmer: true),
          DsSkeleton(shimmer: true),
        ],
      ),
      layout: _stretched,
    );
    expect(tester.binding.transientCallbackCount, 2);

    await pumpAction(
      tester,
      const DsShimmerScope(
        child: Column(
          children: [
            DsSkeleton(shimmer: true),
            DsSkeleton(shimmer: true),
          ],
        ),
      ),
      layout: _stretched,
    );
    expect(tester.binding.transientCallbackCount, 1);
  });

  group('DsBanner', () {
    const title = 'Подтвердите телефон';
    const message = 'Чтобы продолжить, подтвердите номер телефона.';

    testWidgets('a running primary action loads on its button, same size, '
        'and ignores taps', (tester) async {
      var taps = 0;
      Future<Size> pumpBanner({required bool loading}) async {
        await pumpAction(
          tester,
          DsBanner(
            title: title,
            primaryActionLabel: 'Подтвердить',
            onPrimaryAction: () => taps++,
            primaryActionLoading: loading,
          ),
          width: 1440,
          layout: _stretched,
        );
        return tester.getSize(find.byType(DsButton));
      }

      final idle = await pumpBanner(loading: false);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      final loading = await pumpBanner(loading: true);
      expect(loading, idle);
      expect(
        tester.widget<DsButton>(find.byType(DsButton)).loading,
        isTrue,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(DsButton));
      expect(taps, 0);
    });

    for (final tone in DsBannerTone.values) {
      for (final layout in DsBannerLayout.values) {
        testWidgets('${tone.name} ${layout.name}: icon, fill, corners', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await pumpAction(
            tester,
            DsBanner(
              title: title,
              tone: tone,
              layout: layout,
              primaryActionLabel: 'Подтвердить',
              onPrimaryAction: () {},
            ),
            width: 1440,
            layout: _stretched,
          );
          final context = tester.element(find.byType(DsBanner));
          final scheme = context.dsColors;
          final icon = tester.widget<DsIcon>(
            find
                .descendant(
                  of: find.byType(DsBanner),
                  matching: find.byType(DsIcon),
                )
                .first,
          );
          expect(icon.icon, tone.icon);
          expect(icon.size, DsSize.bannerIcon);
          expect(icon.color, switch (tone) {
            DsBannerTone.info => context.dsBrand.brand,
            DsBannerTone.warning => scheme.tertiary,
            DsBannerTone.error => scheme.error,
            DsBannerTone.success => scheme.primary,
            DsBannerTone.offline => scheme.onSurfaceVariant,
          });
          expect(
            tester
                .widget<ColoredBox>(
                  find
                      .descendant(
                        of: find.byType(DsBanner),
                        matching: find.byType(ColoredBox),
                      )
                      .first,
                )
                .color,
            switch (tone) {
              DsBannerTone.info => scheme.secondaryContainer,
              DsBannerTone.warning => scheme.tertiaryContainer,
              DsBannerTone.error => scheme.errorContainer,
              DsBannerTone.success => scheme.surfaceContainerHighest,
              DsBannerTone.offline => scheme.surfaceContainerHigh,
            },
          );
          expect(
            tester.widget<Text>(find.text(title)).style?.color,
            switch (tone) {
              DsBannerTone.info => scheme.onSecondaryContainer,
              DsBannerTone.warning => scheme.onTertiaryContainer,
              DsBannerTone.error => scheme.onErrorContainer,
              DsBannerTone.success || DsBannerTone.offline => scheme.onSurface,
            },
          );
          expect(
            tester.widget<ClipRRect>(find.byType(ClipRRect).first).borderRadius,
            layout == DsBannerLayout.inline
                ? DsShape.radiusLarge
                : DsShape.radiusNone,
          );
          expect(tester.getSize(find.byType(DsBanner)).height, 48);
          expect(
            tester
                .getSemantics(
                  find
                      .descendant(
                        of: find.byType(DsBanner),
                        matching: find.byType(Semantics),
                      )
                      .first,
                )
                .role,
            tone.alert ? SemanticsRole.alert : SemanticsRole.status,
          );
          handle.dispose();
        });
      }
    }

    testWidgets('close and actions call back; close is named', (
      tester,
    ) async {
      final calls = <String>[];
      await pumpAction(
        tester,
        DsBanner(
          title: title,
          message: message,
          primaryActionLabel: 'Повторить',
          onPrimaryAction: () => calls.add('primary'),
          secondaryActionLabel: 'Позже',
          onSecondaryAction: () => calls.add('secondary'),
          onClose: () => calls.add('close'),
        ),
        layout: _stretched,
      );
      await tester.tap(find.text('Повторить'));
      await tester.tap(find.text('Позже'));
      await tester.tap(find.bySemanticsLabel('Close'));
      expect(calls, ['primary', 'secondary', 'close']);
      final buttons = tester.widgetList<DsButton>(find.byType(DsButton));
      expect(
        buttons.map((button) => button.type),
        everyElement(DsButtonType.text),
      );
      expect(
        buttons.map((button) => button.size),
        everyElement(DsButtonSize.small),
      );
    });

    testWidgets('Title + Message: actions under the text at the end', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsBanner(
          title: title,
          message: message,
          primaryActionLabel: 'Подтвердить',
          onPrimaryAction: () {},
        ),
        layout: _stretched,
      );
      final banner = tester.getRect(find.byType(DsBanner));
      final action = tester.getRect(find.byType(DsButton));
      final text = tester.getRect(find.text(message));
      expect(action.top, greaterThanOrEqualTo(text.bottom + 8));
      expect(banner.right - action.right, 4);
      expect(tester.getRect(find.text(title)).top - banner.top, 12);
    });

    testWidgets('a title too long for one row moves the actions below', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsBanner(
          title: longLabel,
          primaryActionLabel: 'Подтвердить',
          onPrimaryAction: () {},
          onClose: () {},
        ),
        width: 320,
        textScale: 2,
        layout: _stretched,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byType(DsButton)).top,
        greaterThan(tester.getRect(find.text(longLabel)).bottom),
      );
      // The title wraps over the full width and is never cut.
      expect(isEllipsized(tester, longLabel), isFalse);
      expect(
        tester.getSize(find.text(longLabel)).height,
        greaterThan(2 * 20 * 2 - 1),
      );
    });

    testWidgets('a short title stays beside the actions', (tester) async {
      await pumpAction(
        tester,
        DsBanner(
          title: 'Ок',
          primaryActionLabel: 'Да',
          onPrimaryAction: () {},
        ),
        layout: _stretched,
      );
      expect(
        tester.getCenter(find.text('Ок')).dy,
        tester.getCenter(find.byType(DsButton)).dy,
      );
      expect(
        tester.getRect(find.byType(DsBanner)).right -
            tester.getRect(find.byType(DsButton)).right,
        4,
      );
    });

    testWidgets('announced as a live region on mobile platforms', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsBanner(title: title, tone: DsBannerTone.offline),
        layout: _stretched,
      );
      var node = tester.getSemantics(find.text(title)) as SemanticsNode?;
      var live = false;
      while (node != null) {
        live = live || node.flagsCollection.isLiveRegion;
        node = node.parent;
      }
      expect(live, isTrue);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('360 wide where the width is unbounded; intrinsic sizes', (
      tester,
    ) async {
      await pumpAction(
        tester,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DsBanner(
            title: title,
            primaryActionLabel: 'Подтвердить',
            onPrimaryAction: () {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(DsBanner)).width,
        DsSize.bannerDefaultWidth,
      );
      await pumpAction(
        tester,
        IntrinsicHeight(
          child: DsBanner(
            title: longLabel,
            primaryActionLabel: 'Подтвердить',
            onPrimaryAction: () {},
          ),
        ),
        width: 320,
        layout: _stretched,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('persistent: no timer is running', (tester) async {
      await pumpAction(
        tester,
        const DsBanner(title: title),
        layout: _stretched,
      );
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pump(const Duration(seconds: 30));
      expect(find.byType(DsBanner), findsOneWidget);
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
                const DsProgress(value: 0.3, valueLabel: '30%'),
                const DsProgress(
                  type: DsProgressType.circular,
                  valueLabel: '…',
                ),
                for (final type in DsSkeletonType.values)
                  DsSkeleton(type: type),
                for (final layout in DsBannerLayout.values) ...[
                  DsBanner(
                    title: longLabel,
                    layout: layout,
                    primaryActionLabel: longLabel,
                    onPrimaryAction: () {},
                    secondaryActionLabel: longLabel,
                    onSecondaryAction: () {},
                    onClose: () {},
                  ),
                  DsBanner(
                    title: longLabel,
                    message: longLabel,
                    layout: layout,
                    primaryActionLabel: longLabel,
                    onPrimaryAction: () {},
                    secondaryActionLabel: longLabel,
                    onSecondaryAction: () {},
                    onClose: () {},
                  ),
                ],
              ],
            ),
          ),
          width: width,
          textScale: 2,
          layout: (child) => child,
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
