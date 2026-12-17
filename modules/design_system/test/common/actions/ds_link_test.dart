import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  void noop() {}

  TextDecoration? decorationOf(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style?.decoration;

  testWidgets('hugs its label with 2 · 4 padding in body styles', (
    tester,
  ) async {
    for (final (size, height) in [
      (DsLinkSize.medium, 24.0),
      (DsLinkSize.large, 28.0),
    ]) {
      await pumpAction(
        tester,
        DsLink(label: 'Правила сообщества', onPressed: noop, size: size),
        width: 1440,
      );
      final box = tester.getRect(actionFrame);
      final label = tester.getRect(find.text('Правила сообщества'));
      expect(box.height, height, reason: '$size');
      expect(label.left - box.left, 4, reason: '$size');
      expect(box.right - label.right, 4, reason: '$size');
      expect(label.top - box.top, 2, reason: '$size');
      expect(frameOf(tester).shape, DsShape.shapeExtraSmall);
    }
  });

  testWidgets('the touch target is 48 × 48 without a larger box', (
    tester,
  ) async {
    var taps = 0;
    await pumpAction(
      tester,
      DsLink(label: 'Ок', onPressed: () => taps++),
    );
    final box = tester.getRect(actionFrame);
    expect(box.height, 24);
    expect(box.width, lessThan(48));

    await tester.tapAt(box.center - const Offset(0, 23));
    await tester.tapAt(box.center + const Offset(23, 0));
    expect(taps, 2);
    await tester.tapAt(box.center - const Offset(0, 25));
    expect(taps, 2);
  });

  testWidgets('underlined while hovered, a link in semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpAction(
      tester,
      DsLink(
        label: 'Поддержка',
        onPressed: noop,
        showExternalIcon: true,
      ),
    );
    expect(decorationOf(tester, 'Поддержка'), TextDecoration.none);
    expect(tester.getSize(find.byType(DsIcon)), const Size.square(16));
    expect(
      tester.getSemantics(semanticsOf(DsLink)),
      isSemantics(isLink: true, label: 'Поддержка'),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(actionFrame));
    addTearDown(mouse.removePointer);
    await tester.pumpAndSettle();
    expect(decorationOf(tester, 'Поддержка'), TextDecoration.underline);
    semantics.dispose();
  });

  testWidgets('wraps a long label by words instead of cutting it', (
    tester,
  ) async {
    await pumpAction(
      tester,
      DsLink(label: longLabel, onPressed: noop),
      width: 240,
    );
    final text = tester.widget<Text>(find.text(longLabel));
    expect(text.maxLines, isNull);
    expect(text.overflow, isNull);
    expect(tester.getSize(actionFrame).height, greaterThan(24));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the touch target is 24 × 24 on a pointer platform', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    var taps = 0;
    await pumpAction(
      tester,
      DsLink(label: 'Ок', onPressed: () => taps++),
    );
    final box = tester.getRect(actionFrame);
    // The box is already 24 high: no widening above or below it.
    await tester.tapAt(box.center - const Offset(0, 11));
    expect(taps, 1);
    await tester.tapAt(box.center - const Offset(0, 14));
    expect(taps, 1);
    debugDefaultTargetPlatformOverride = null;
  });
}
