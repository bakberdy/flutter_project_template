import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  void noop() {}

  group('variants', () {
    testWidgets('every type, size and tone has the Figma height', (
      tester,
    ) async {
      const heights = {
        DsButtonSize.small: 40.0,
        DsButtonSize.medium: 48.0,
        DsButtonSize.large: 64.0,
      };
      for (final type in DsButtonType.values) {
        for (final size in DsButtonSize.values) {
          for (final tone in DsActionTone.values) {
            await pumpAction(
              tester,
              DsButton(
                label: 'Продолжить',
                onPressed: noop,
                type: type,
                size: size,
                tone: tone,
              ),
            );
            final box = visualSize(tester);
            final reason = '$type $size $tone';
            expect(box.height, heights[size], reason: reason);
            expect(box.width, greaterThanOrEqualTo(64), reason: reason);
            expect(tester.takeException(), isNull, reason: reason);
          }
        }
      }
    });

    testWidgets('padding is 24 on Small and Medium, 32 on Large', (
      tester,
    ) async {
      const sides = {
        DsButtonSize.small: 24.0,
        DsButtonSize.medium: 24.0,
        DsButtonSize.large: 32.0,
      };
      for (final MapEntry(key: size, value: side) in sides.entries) {
        await pumpAction(
          tester,
          DsButton(label: 'Продолжить', onPressed: noop, size: size),
        );
        final button = tester.getRect(find.byType(DsButton));
        final label = tester.getRect(find.text('Продолжить'));
        expect(label.left - button.left, side, reason: '$size');
        expect(button.right - label.right, side, reason: '$size');
        expect(label.center.dy, button.center.dy, reason: '$size');
      }
    });

    testWidgets('colors come from the scheme roles of the Figma variants', (
      tester,
    ) async {
      Future<DsButton> pump(DsButtonType type, DsActionTone tone) => pumpAction(
        tester,
        DsButton(label: 'A', onPressed: noop, type: type, tone: tone),
      ).then((_) => tester.widget<DsButton>(find.byType(DsButton)));

      await pump(DsButtonType.primary, DsActionTone.normal);
      final scheme = schemeOf(tester);
      var style = frameOf(tester).style;
      expect(style.background, scheme.primary);
      expect(style.content, scheme.onPrimary);
      expect(style.focusRing, scheme.onPrimary);

      await pump(DsButtonType.primary, DsActionTone.destructive);
      style = frameOf(tester).style;
      expect(style.background, scheme.error);
      expect(style.content, scheme.onError);

      await pump(DsButtonType.secondary, DsActionTone.normal);
      style = frameOf(tester).style;
      expect(style.background, scheme.secondaryContainer);
      expect(style.content, scheme.onSecondaryContainer);
      expect(style.focusRing, scheme.primary);

      await pump(DsButtonType.secondary, DsActionTone.destructive);
      style = frameOf(tester).style;
      expect(style.background, scheme.errorContainer);
      expect(style.content, scheme.onErrorContainer);
      expect(style.focusRing, scheme.error);

      await pump(DsButtonType.outlined, DsActionTone.normal);
      style = frameOf(tester).style;
      expect(style.background, isNull);
      expect(style.border?.color, scheme.outline);
      expect(style.border?.width, 1);
      expect(style.content, scheme.primary);

      await pump(DsButtonType.outlined, DsActionTone.destructive);
      style = frameOf(tester).style;
      expect(style.border?.color, scheme.outline);
      expect(style.content, scheme.error);

      await pump(DsButtonType.text, DsActionTone.normal);
      style = frameOf(tester).style;
      expect(style.background, isNull);
      expect(style.border, isNull);
      expect(style.content, scheme.primary);

      // The label is painted in the content color.
      final text = tester.widget<Text>(find.text('A'));
      expect(text.style?.color, scheme.primary);
    });
  });

  group('loading', () {
    testWidgets('shows a spinner in the label color and keeps the size', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsButton(
          label: 'Сохранить',
          onPressed: null,
          leadingIcon: DsIcons.add,
        ),
      );
      Future<void> pump({required bool loading, VoidCallback? onPressed}) =>
          pumpAction(
            tester,
            DsButton(
              label: 'Сохранить',
              onPressed: onPressed,
              loading: loading,
              leadingIcon: DsIcons.add,
            ),
          );

      var taps = 0;
      void tap() => taps++;
      await pump(loading: false, onPressed: tap);
      final idle = visualSize(tester);

      await pump(loading: true, onPressed: tap);
      expect(visualSize(tester), idle);
      final spinner = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(spinner.color, schemeOf(tester).onPrimary);
      expect(
        tester.getSize(find.byType(CircularProgressIndicator)),
        const Size.square(20),
      );
      final label = tester.widget<Visibility>(
        find.ancestor(
          of: find.text('Сохранить'),
          matching: find.byType(Visibility),
        ),
      );
      expect(label.visible, isFalse);
      expect(label.maintainSize, isTrue);

      await tester.tap(find.byType(DsButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('keeps keyboard focus when it starts loading', (
      tester,
    ) async {
      Future<void> pump({required bool loading}) => pumpAction(
        tester,
        DsButton(label: 'Сохранить', onPressed: noop, loading: loading),
      );
      await pump(loading: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      FocusNode? focused() => FocusManager.instance.primaryFocus;
      final before = focused();
      expect(before?.context, isNotNull);
      expect(
        find.ancestor(
          of: find.byWidgetPredicate((w) => w == before?.context?.widget),
          matching: find.byType(DsButton),
        ),
        findsOne,
      );

      await pump(loading: true);
      expect(focused(), same(before));
      expect(focused()?.hasPrimaryFocus, isTrue);
    });

    testWidgets('announces busy through the localized loading value', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsButton(label: 'Сохранить', onPressed: noop, loading: true),
        locale: const Locale('ru'),
      );
      expect(
        tester.getSemantics(semanticsOf(DsButton)),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          label: 'Сохранить',
          value: 'Загрузка',
        ),
      );
      semantics.dispose();
    });
  });

  testWidgets('disabled uses the DsState opacities and ignores taps', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpAction(
      tester,
      const DsButton(label: 'Далее', onPressed: null),
    );
    final scheme = schemeOf(tester);
    final style = frameOf(tester).style;
    expect(
      style.background,
      scheme.onSurface.withValues(alpha: DsState.disabledContainer),
    );
    expect(
      style.content,
      scheme.onSurface.withValues(alpha: DsState.disabledContent),
    );
    expect(
      tester.getSemantics(semanticsOf(DsButton)),
      isSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        label: 'Далее',
      ),
    );

    await pumpAction(
      tester,
      const DsButton(
        label: 'Далее',
        onPressed: null,
        type: DsButtonType.outlined,
      ),
    );
    expect(frameOf(tester).style.border?.color, scheme.outlineVariant);
    expect(frameOf(tester).style.background, isNull);
    semantics.dispose();
  });

  testWidgets('icons are 24 dp glyphs in the label color', (tester) async {
    await pumpAction(
      tester,
      DsButton(
        label: 'Далее',
        onPressed: noop,
        type: DsButtonType.outlined,
        leadingIcon: DsIcons.arrowBack,
        trailingIcon: DsIcons.arrowForward,
      ),
    );
    final scheme = schemeOf(tester);
    final icons = find.byType(DsIcon);
    expect(icons, findsNWidgets(2));
    for (final icon in tester.elementList(icons)) {
      expect(tester.getSize(find.byWidget(icon.widget)), const Size(24, 24));
    }
    final filter = tester
        .widget<SvgPicture>(find.byType(SvgPicture).first)
        .colorFilter;
    expect(filter, ColorFilter.mode(scheme.primary, BlendMode.srcIn));

    final button = tester.getRect(find.byType(DsButton));
    final leading = tester.getRect(icons.first);
    final label = tester.getRect(find.text('Далее'));
    final trailing = tester.getRect(icons.last);
    expect(leading.left - button.left, 24);
    expect(label.left - leading.right, 8);
    expect(trailing.left - label.right, 8);
    expect(button.right - trailing.right, 24);
  });

  testWidgets('Small keeps a 40 dp box and a 48 dp touch target', (
    tester,
  ) async {
    var taps = 0;
    await pumpAction(
      tester,
      DsButton(
        label: 'Ок',
        onPressed: () => taps++,
        size: DsButtonSize.small,
      ),
    );
    final box = tester.getRect(find.byType(DsButton));
    expect(box.height, 40);

    await tester.tapAt(box.topCenter - const Offset(0, 3));
    await tester.tapAt(box.bottomCenter + const Offset(0, 3));
    await tester.pump();
    expect(taps, 2);

    await tester.tapAt(box.topCenter - const Offset(0, 6));
    await tester.pump();
    expect(taps, 2);
  });

  group('layout', () {
    testWidgets('hugs in a Row, fills a stretched Column and a SizedBox', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsButton(label: 'Ок', onPressed: noop),
        layout: (child) => Row(children: [child]),
      );
      // Hugs: 24 + label + 24.
      expect(
        visualSize(tester).width,
        tester.getSize(find.text('Ок')).width + 48,
      );

      await pumpAction(
        tester,
        DsButton(
          label: 'Далее',
          onPressed: noop,
          leadingIcon: DsIcons.add,
        ),
        layout: (child) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [child],
        ),
      );
      expect(visualSize(tester).width, 440);
      final button = tester.getRect(find.byType(DsButton));
      final icon = tester.getRect(find.byType(DsIcon));
      final label = tester.getRect(find.text('Далее'));
      // The icon sits on the padding; the label fills the rest, centred.
      expect(icon.left, button.left + 24);
      expect(label.left, icon.right + 8);
      expect(label.right, button.right - 24);
      expect(
        tester.widget<Text>(find.text('Далее')).textAlign,
        TextAlign.center,
      );

      await pumpAction(
        tester,
        SizedBox(
          width: 400,
          child: DsButton(label: 'Далее', onPressed: noop),
        ),
      );
      expect(visualSize(tester).width, 400);
    });

    testWidgets('a long label ellipsizes at 320 and stays one line', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsButton(
          label: longLabel,
          onPressed: noop,
          leadingIcon: DsIcons.add,
          trailingIcon: DsIcons.arrowForward,
        ),
        width: 320,
      );
      expect(tester.takeException(), isNull);
      expect(visualSize(tester), const Size(320, 48));
      expect(isEllipsized(tester, longLabel), isTrue);
      expect(find.byType(DsIcon), findsNWidgets(2));
    });

    testWidgets('at text scale 2 the height grows instead of clipping', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsButton(label: longLabel, onPressed: noop),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      final size = visualSize(tester);
      expect(size.height, greaterThan(48));
      expect(size.height, 12 + 40 + 12);
      expect(isEllipsized(tester, longLabel), isTrue);
    });
  });

  testWidgets('keyboard focus draws a 2 dp inner ring without layout change', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await pumpAction(
      tester,
      DsButton(
        label: 'Далее',
        onPressed: noop,
        type: DsButtonType.outlined,
      ),
    );
    final before = tester.getRect(find.byType(DsButton));
    expect(focusRingOf(tester), isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    final ring = focusRingOf(tester);
    final side = (ring?.shape as OutlinedBorder?)?.side;
    expect(side?.width, 2);
    expect(side?.strokeAlign, BorderSide.strokeAlignInside);
    expect(side?.color, schemeOf(tester).primary);
    expect(tester.getRect(find.byType(DsButton)), before);
  });
}
